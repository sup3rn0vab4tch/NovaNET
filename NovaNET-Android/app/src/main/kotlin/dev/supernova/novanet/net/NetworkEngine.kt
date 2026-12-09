package dev.supernova.novanet.net

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.TrafficStats
import android.net.wifi.WifiManager
import android.os.BatteryManager
import android.os.Build
import android.os.Environment
import android.os.StatFs
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.sync.Semaphore
import kotlinx.coroutines.sync.withPermit
import kotlinx.coroutines.withContext
import java.io.BufferedInputStream
import java.io.InputStream
import java.net.DatagramPacket
import java.net.DatagramSocket
import java.net.HttpURLConnection
import java.net.Inet4Address
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.NetworkInterface
import java.net.ServerSocket
import java.net.Socket
import java.net.URL
import java.nio.charset.StandardCharsets
import java.util.concurrent.atomic.AtomicInteger
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.roundToInt

// ============================================================================
// DATA MODELS
// ============================================================================

data class AdapterInfo(
    val name: String,
    val ipv4: String,
    val prefix: Int,
    val ipv6: String,
    val mtu: Int,
    val isUp: Boolean
)

data class IpWifiSummary(
    val transport: String,
    val activeIface: String,
    val localIpv4: String,
    val gateway: String,
    val dnsServers: List<String>,
    val wifiLinkMbps: Int,
    val wifiFreqMhz: Int,
    val wifiRssiDbm: Int,
    val adapters: List<AdapterInfo>
)

data class DeviceSpecs(
    val model: String,
    val manufacturer: String,
    val androidVersion: String,
    val apiLevel: Int,
    val soc: String,
    val cpuCores: Int,
    val abis: String,
    val ramUsedGb: Double,
    val ramTotalGb: Double,
    val storageUsedGb: Double,
    val storageTotalGb: Double,
    val batteryPct: Int,
    val batteryTempC: Double,
    val batteryVoltageMv: Int,
    val batteryStatus: String
)

enum class DeviceKind { ROUTER, PC, LAPTOP, PHONE, SERVER, UNKNOWN }

data class DiscoveredHost(
    val id: Int,
    val ip: String,
    val hostname: String,
    val info: String,
    val kind: DeviceKind,
    val isGateway: Boolean = false,
    val isLocal: Boolean = false,
    val openPorts: List<Int> = emptyList(),
    val osGuess: String = ""
)

data class DeepHostResult(
    val ip: String,
    val nbnsName: String,
    val mdnsName: String,
    val reverseDns: String,
    val openPorts: List<Pair<Int, String>>,
    val sshBanner: String,
    val httpTitle: String,
    val httpServer: String,
    val osGuess: String,
    val kind: DeviceKind,
    val bestHostname: String
)

data class TroubleshootReport(
    val transport: String,
    val localIp: String,
    val gatewayIp: String,
    val gatewayOk: Boolean,
    val gatewayMs: Double,
    val dnsGoogleOk: Boolean,
    val dnsGoogleIp: String,
    val dnsCfOk: Boolean,
    val httpsOk: Boolean,
    val httpsMs: Double,
    val notes: List<String>
)

data class SpeedTestResult(
    val latencyMs: Double,
    val downloadMbps: Double,
    val uploadMbps: Double,
    val error: String? = null
)

data class AiEndpointResult(
    val port: Int,
    val serviceName: String,
    val status: String,
    val details: String,
    val models: List<String> = emptyList(),
    val ttftMs: Double? = null,
    val tokPerSec: Double? = null
)

data class LanAiHit(
    val ip: String,
    val label: String,
    val port: Int,
    val service: String,
    val models: String
)

data class PeerBenchResult(
    val mode: String,
    val peer: String,
    val bytesTransferred: Long,
    val elapsedSec: Double,
    val mbps: Double,
    val error: String? = null
)

data class JitterResult(
    val peer: String,
    val sent: Int,
    val received: Int,
    val lossPct: Double,
    val minMs: Double,
    val avgMs: Double,
    val maxMs: Double,
    val jitterMs: Double
)

data class PortSweepHit(
    val port: Int,
    val service: String,
    val banner: String
)

// ============================================================================
// CORE NETWORK ENGINE
// ============================================================================

object NetworkEngine {

    val AI_PORTS: List<Pair<Int, String>> = listOf(
        11434 to "Ollama / Qwen",
        1234  to "LM Studio",
        9931  to "llama.cpp",
        8080  to "llama.cpp / Web",
        8000  to "vLLM / FastAPI",
        5000  to "HALO / Flask",
        5001  to "KoboldCPP",
        3000  to "Open WebUI",
        8188  to "ComfyUI / Flux",
        7860  to "Forge / A1111"
    )

    val QUICK_PORTS: List<Pair<Int, String>> = listOf(
        21 to "FTP", 22 to "SSH", 23 to "Telnet", 25 to "SMTP", 53 to "DNS",
        80 to "HTTP", 110 to "POP3", 135 to "RPC", 139 to "NetBIOS", 143 to "IMAP",
        443 to "HTTPS", 445 to "SMB", 548 to "AFP", 631 to "IPP/Print",
        1234 to "LM Studio", 3000 to "Open WebUI", 3306 to "MySQL", 3389 to "RDP",
        5000 to "HALO/Flask", 5001 to "KoboldCPP", 5432 to "Postgres",
        5555 to "ADB", 5900 to "VNC", 6379 to "Redis", 7860 to "Forge/A1111",
        8000 to "vLLM", 8080 to "HTTP-Alt", 8188 to "ComfyUI", 9100 to "Printer",
        9931 to "llama.cpp", 11434 to "Ollama", 52010 to "NovaNET-Bench"
    )

    private val DEEP_PORTS: List<Pair<Int, String>> = listOf(
        22 to "SSH", 53 to "DNS", 80 to "HTTP", 135 to "MS-RPC", 139 to "NetBIOS",
        443 to "HTTPS", 445 to "SMB", 548 to "macOS AFP", 631 to "IPP Printer",
        3389 to "RDP", 5000 to "HALO/Flask", 5555 to "Android ADB", 7000 to "AirPlay",
        8008 to "Chromecast", 8080 to "HTTP-Alt", 8188 to "ComfyUI", 9100 to "JetDirect",
        11434 to "Ollama", 62078 to "iOS lockdownd"
    )

    // ------------------------------------------------------------------------
    // [1] IP & WI-FI INFO
    // ------------------------------------------------------------------------
    suspend fun getIpWifiInfo(context: Context): IpWifiSummary = withContext(Dispatchers.IO) {
        val cm = context.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val activeNet = cm.activeNetwork
        val caps = activeNet?.let { cm.getNetworkCapabilities(it) }
        val linkProps = activeNet?.let { cm.getLinkProperties(it) }

        val transport = when {
            caps == null -> "Offline"
            caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "Wi-Fi"
            caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "Ethernet"
            caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "Cellular"
            caps.hasTransport(NetworkCapabilities.TRANSPORT_VPN) -> "VPN"
            else -> "Other"
        }

        val activeIface = linkProps?.interfaceName ?: "N/A"
        val dnsList = linkProps?.dnsServers?.mapNotNull { it.hostAddress } ?: emptyList()
        val gw = linkProps?.routes
            ?.firstOrNull { it.isDefaultRoute && it.gateway is Inet4Address }
            ?.gateway?.hostAddress
            ?: linkProps?.routes?.firstOrNull { it.gateway is Inet4Address }?.gateway?.hostAddress
            ?: "N/A"

        var localV4 = linkProps?.linkAddresses
            ?.firstOrNull { it.address is Inet4Address }
            ?.address?.hostAddress ?: "N/A"

        val adapters = mutableListOf<AdapterInfo>()
        try {
            val ifaces = NetworkInterface.getNetworkInterfaces()?.toList() ?: emptyList()
            for (ni in ifaces) {
                if (ni.isLoopback) continue
                var v4 = ""
                var pfx = 0
                var v6 = ""
                for (ia in ni.interfaceAddresses) {
                    val addr = ia.address
                    if (addr is Inet4Address && v4.isEmpty()) {
                        v4 = addr.hostAddress ?: ""
                        pfx = ia.networkPrefixLength.toInt()
                    } else if (addr !is Inet4Address && v6.isEmpty()) {
                        v6 = (addr.hostAddress ?: "").substringBefore("%")
                    }
                }
                if (v4.isNotEmpty() || v6.isNotEmpty()) {
                    if (localV4 == "N/A" && v4.isNotEmpty() && !v4.startsWith("169.254.")) {
                        localV4 = v4
                    }
                    adapters.add(
                        AdapterInfo(
                            name = ni.name,
                            ipv4 = v4.ifEmpty { "-" },
                            prefix = pfx,
                            ipv6 = v6.ifEmpty { "-" },
                            mtu = runCatching { ni.mtu }.getOrDefault(0),
                            isUp = runCatching { ni.isUp }.getOrDefault(false)
                        )
                    )
                }
            }
        } catch (_: Exception) {}

        var linkMbps = -1
        var freqMhz = -1
        var rssiDbm = -127
        try {
            @Suppress("DEPRECATION")
            val wm = context.applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
            @Suppress("DEPRECATION")
            val wi = wm.connectionInfo
            if (wi != null && wi.networkId != -1 || (wi != null && wi.linkSpeed > 0)) {
                linkMbps = wi.linkSpeed
                freqMhz = wi.frequency
                rssiDbm = wi.rssi
            }
        } catch (_: Exception) {}

        IpWifiSummary(
            transport = transport,
            activeIface = activeIface,
            localIpv4 = localV4,
            gateway = gw,
            dnsServers = dnsList,
            wifiLinkMbps = linkMbps,
            wifiFreqMhz = freqMhz,
            wifiRssiDbm = rssiDbm,
            adapters = adapters.sortedByDescending { it.name == activeIface }
        )
    }

    // ------------------------------------------------------------------------
    // [2] DEVICE SPECS & STORAGE
    // ------------------------------------------------------------------------
    suspend fun getDeviceSpecs(context: Context): DeviceSpecs = withContext(Dispatchers.IO) {
        val am = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val mi = ActivityManager.MemoryInfo()
        am.getMemoryInfo(mi)
        val totalRam = mi.totalMem / (1024.0 * 1024.0 * 1024.0)
        val availRam = mi.availMem / (1024.0 * 1024.0 * 1024.0)

        val stat = StatFs(Environment.getDataDirectory().path)
        val totalStor = (stat.blockCountLong * stat.blockSizeLong) / (1024.0 * 1024.0 * 1024.0)
        val freeStor = (stat.availableBlocksLong * stat.blockSizeLong) / (1024.0 * 1024.0 * 1024.0)

        val bat = context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val level = bat?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
        val scale = bat?.getIntExtra(BatteryManager.EXTRA_SCALE, 100) ?: 100
        val pct = if (level >= 0 && scale > 0) (level * 100) / scale else -1
        val tempC = (bat?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, 0) ?: 0) / 10.0
        val voltMv = bat?.getIntExtra(BatteryManager.EXTRA_VOLTAGE, 0) ?: 0
        val statusStr = when (bat?.getIntExtra(BatteryManager.EXTRA_STATUS, -1)) {
            BatteryManager.BATTERY_STATUS_CHARGING -> "Charging"
            BatteryManager.BATTERY_STATUS_FULL -> "Full"
            BatteryManager.BATTERY_STATUS_DISCHARGING -> "Discharging"
            BatteryManager.BATTERY_STATUS_NOT_CHARGING -> "Not Charging"
            else -> "Unknown"
        }

        val soc = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            "${Build.SOC_MANUFACTURER} ${Build.SOC_MODEL}".trim().ifEmpty { Build.HARDWARE }
        } else Build.HARDWARE

        DeviceSpecs(
            model = Build.MODEL,
            manufacturer = Build.MANUFACTURER.replaceFirstChar { it.uppercase() },
            androidVersion = Build.VERSION.RELEASE,
            apiLevel = Build.VERSION.SDK_INT,
            soc = soc,
            cpuCores = Runtime.getRuntime().availableProcessors(),
            abis = Build.SUPPORTED_ABIS.joinToString(", "),
            ramUsedGb = max(0.0, totalRam - availRam),
            ramTotalGb = totalRam,
            storageUsedGb = max(0.0, totalStor - freeStor),
            storageTotalGb = totalStor,
            batteryPct = pct,
            batteryTempC = tempC,
            batteryVoltageMv = voltMv,
            batteryStatus = statusStr
        )
    }

    // ------------------------------------------------------------------------
    // [3] ACTIVE /24 SUBNET SWEEPER
    // ------------------------------------------------------------------------
    suspend fun sweepSubnet(
        context: Context,
        customBase: String,
        favLabels: Map<String, String>,
        onProgress: (Int, Int) -> Unit
    ): Pair<String, List<DiscoveredHost>> = withContext(Dispatchers.IO) {
        val info = getIpWifiInfo(context)
        val localIp = info.localIpv4
        val gwIp = info.gateway

        val base = if (customBase.isNotBlank()) {
            val parts = customBase.trim().split(".")
            if (parts.size >= 3) "${parts[0]}.${parts[1]}.${parts[2]}" else "192.168.0"
        } else if (localIp.count { it == '.' } == 3) {
            localIp.substringBeforeLast(".")
        } else if (gwIp.count { it == '.' } == 3) {
            gwIp.substringBeforeLast(".")
        } else "192.168.0"

        val done = AtomicInteger(0)
        val sem = Semaphore(48)
        val probePorts = intArrayOf(80, 443, 445, 22, 53, 8080, 62078, 5555, 11434, 8188)

        val found = coroutineScope {
            (1..254).map { hostOctet ->
                async(Dispatchers.IO) {
                    sem.withPermit {
                        val ip = "$base.$hostOctet"
                        var alive = (ip == localIp || ip == gwIp)
                        val hitPorts = mutableListOf<Int>()

                        if (!alive) {
                            // Fast ICMP/Echo reachability first
                            alive = runCatching { InetAddress.getByName(ip).isReachable(220) }.getOrDefault(false)
                        }
                        if (!alive) {
                            // TCP connect fallback for ICMP-blocked hosts (Windows/iOS/Android)
                            for (p in probePorts) {
                                if (tcpProbe(ip, p, 140)) {
                                    alive = true
                                    hitPorts.add(p)
                                    break
                                }
                            }
                        }

                        val cur = done.incrementAndGet()
                        if (cur % 8 == 0 || cur == 254) onProgress(cur, 254)

                        if (!alive) return@withPermit null

                        val isGw = (ip == gwIp)
                        val isMe = (ip == localIp)
                        val fav = favLabels[ip]
                        val rdns = if (fav == null && !isMe) {
                            runCatching {
                                val addr = InetAddress.getByName(ip)
                                val hn = addr.canonicalHostName
                                if (hn != ip) hn.substringBefore(".") else ""
                            }.getOrDefault("")
                        } else ""

                        val hostName = when {
                            fav != null -> fav
                            isMe -> "${Build.MODEL} (This)"
                            rdns.isNotBlank() -> rdns
                            isGw -> "Gateway"
                            else -> "Unknown"
                        }

                        val kind = classifyKind(hostName, "", hitPorts, isGw, isMe)
                        val detail = buildString {
                            if (isGw) append("[GW] ")
                            if (isMe) append("[THIS] ")
                            if (hitPorts.isNotEmpty()) append("Ports: ${hitPorts.joinToString(",")}")
                            else append("Alive")
                        }.trim()

                        Triple(hostOctet, ip, DiscoveredHost(
                            id = 0,
                            ip = ip,
                            hostname = hostName,
                            info = detail,
                            kind = kind,
                            isGateway = isGw,
                            isLocal = isMe,
                            openPorts = hitPorts
                        ))
                    }
                }
            }.awaitAll().filterNotNull()
        }

        val sorted = found.sortedBy { it.first }.mapIndexed { idx, (_, _, h) ->
            h.copy(id = idx + 1)
        }
        base to sorted
    }

    // ------------------------------------------------------------------------
    // [3] -> [D] DEEP HOST FINGERPRINTER (NBNS + mDNS + 19-PORT BANNER GRAB)
    // ------------------------------------------------------------------------
    suspend fun deepFingerprintHost(ip: String, existingHost: String): DeepHostResult = withContext(Dispatchers.IO) {
        coroutineScope {
            val nbnsDef = async { queryNbns(ip) }
            val mdnsDef = async { queryMdnsPtr(ip) }
            val rdnsDef = async {
                runCatching {
                    val h = InetAddress.getByName(ip).canonicalHostName
                    if (h != ip) h.substringBefore(".") else ""
                }.getOrDefault("")
            }
            val portsDef = async {
                DEEP_PORTS.map { (port, svc) ->
                    async {
                        if (tcpProbe(ip, port, 260)) port to svc else null
                    }
                }.awaitAll().filterNotNull().sortedBy { it.first }
            }

            val nbns = nbnsDef.await()
            val mdns = mdnsDef.await()
            val rdns = rdnsDef.await()
            val openPorts = portsDef.await()
            val pNums = openPorts.map { it.first }

            val sshBanner = if (22 in pNums) grabTcpBanner(ip, 22, 450) else ""
            val (httpTitle, httpServer) = when {
                80 in pNums -> grabHttpMeta(ip, 80)
                8080 in pNums -> grabHttpMeta(ip, 8080)
                else -> "" to ""
            }

            val osGuess = when {
                62078 in pNums -> "Apple iOS / iPadOS"
                548 in pNums || 7000 in pNums -> "Apple macOS / AirPlay"
                5555 in pNums -> "Android (ADB)"
                8008 in pNums -> "Google Cast / Smart TV"
                3389 in pNums || 135 in pNums || (445 in pNums && nbns.isNotBlank()) -> "Windows"
                631 in pNums || 9100 in pNums -> "Network Printer"
                11434 in pNums || 8188 in pNums || 5000 in pNums -> "AI Host / Server"
                sshBanner.contains("Ubuntu", true) -> "Linux (Ubuntu)"
                sshBanner.contains("Debian", true) -> "Linux (Debian)"
                sshBanner.contains("Kali", true) -> "Linux (Kali)"
                22 in pNums -> "Linux / Unix"
                53 in pNums && 80 in pNums -> "Router / Gateway"
                httpServer.isNotBlank() -> "Web Device ($httpServer)"
                else -> "Unknown OS"
            }

            val bestHost = listOf(
                if (existingHost != "Unknown" && existingHost != "Gateway") existingHost else "",
                nbns,
                mdns,
                rdns,
                httpTitle.take(20)
            ).firstOrNull { it.isNotBlank() } ?: "Unknown"

            val kind = classifyKind(bestHost, "$osGuess $httpTitle $httpServer $sshBanner", pNums, false, false)

            DeepHostResult(
                ip = ip,
                nbnsName = nbns,
                mdnsName = mdns,
                reverseDns = rdns,
                openPorts = openPorts,
                sshBanner = sshBanner,
                httpTitle = httpTitle,
                httpServer = httpServer,
                osGuess = osGuess,
                kind = kind,
                bestHostname = bestHost
            )
        }
    }

    private fun queryNbns(ip: String): String {
        return try {
            val pkt = byteArrayOf(
                0xA1.toByte(), 0xB2.toByte(), 0x00, 0x00, 0x00, 0x01,
                0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
                0x20, 0x43, 0x4B,
                0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41,
                0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41,
                0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41,
                0x00, 0x00, 0x21, 0x00, 0x01
            )
            DatagramSocket().use { sock ->
                sock.soTimeout = 320
                sock.send(DatagramPacket(pkt, pkt.size, InetAddress.getByName(ip), 137))
                val buf = ByteArray(1024)
                val resp = DatagramPacket(buf, buf.size)
                sock.receive(resp)
                val len = resp.length
                if (len < 57) return ""
                val count = buf[56].toInt() and 0xFF
                var off = 57
                for (i in 0 until count) {
                    if (off + 18 > len) break
                    val name = String(buf, off, 15, StandardCharsets.US_ASCII).trim()
                    val suffix = buf[off + 15].toInt() and 0xFF
                    val flags = ((buf[off + 16].toInt() and 0xFF) shl 8) or (buf[off + 17].toInt() and 0xFF)
                    val isGroup = (flags and 0x8000) != 0
                    if (suffix == 0x00 && !isGroup && name.isNotBlank()) return name
                    off += 18
                }
                ""
            }
        } catch (_: Exception) { "" }
    }

    private fun queryMdnsPtr(ip: String): String {
        return try {
            val parts = ip.split(".").reversed()
            if (parts.size != 4) return ""
            val labels = parts + listOf("in-addr", "arpa")
            val q = mutableListOf<Byte>(
                0x00, 0x00, 0x00, 0x00, 0x00, 0x01,
                0x00, 0x00, 0x00, 0x00, 0x00, 0x00
            )
            for (lbl in labels) {
                val b = lbl.toByteArray(StandardCharsets.US_ASCII)
                q.add(b.size.toByte())
                b.forEach { q.add(it) }
            }
            q.addAll(listOf(0x00, 0x00, 0x0C, 0x00, 0x01))
            val pkt = q.toByteArray()
            DatagramSocket().use { sock ->
                sock.soTimeout = 320
                sock.send(DatagramPacket(pkt, pkt.size, InetAddress.getByName(ip), 5353))
                val buf = ByteArray(1024)
                val resp = DatagramPacket(buf, buf.size)
                sock.receive(resp)
                val raw = String(buf, 0, resp.length, StandardCharsets.ISO_8859_1)
                val m = Regex("([A-Za-z0-9_-]{2,32})\\x05local").find(raw)
                m?.groupValues?.get(1)?.let { "$it.local" } ?: ""
            }
        } catch (_: Exception) { "" }
    }

    private fun grabTcpBanner(ip: String, port: Int, timeoutMs: Int): String {
        return try {
            Socket().use { s ->
                s.connect(InetSocketAddress(ip, port), timeoutMs)
                s.soTimeout = timeoutMs
                val buf = ByteArray(256)
                val n = s.getInputStream().read(buf)
                if (n > 0) String(buf, 0, n, StandardCharsets.UTF_8).lineSequence().firstOrNull()?.trim() ?: "" else ""
            }
        } catch (_: Exception) { "" }
    }

    private fun grabHttpMeta(ip: String, port: Int): Pair<String, String> {
        return try {
            val conn = (URL("http://$ip:$port/").openConnection() as HttpURLConnection).apply {
                connectTimeout = 450
                readTimeout = 450
                instanceFollowRedirects = false
                setRequestProperty("User-Agent", "NovaNET/2.5")
            }
            val server = conn.getHeaderField("Server") ?: ""
            val body = runCatching {
                val stream = if (conn.responseCode >= 400) conn.errorStream else conn.inputStream
                stream?.bufferedReader()?.readText()?.take(4096) ?: ""
            }.getOrDefault("")
            conn.disconnect()
            val title = Regex("<title[^>]*>([^<]{1,60})</title>", RegexOption.IGNORE_CASE)
                .find(body)?.groupValues?.get(1)?.replace(Regex("\\s+"), " ")?.trim() ?: ""
            title to server
        } catch (_: Exception) { "" to "" }
    }

    fun classifyKind(
        hostname: String,
        meta: String,
        ports: List<Int>,
        isGateway: Boolean,
        isLocal: Boolean
    ): DeviceKind {
        if (isGateway) return DeviceKind.ROUTER
        if (isLocal) return DeviceKind.PHONE
        val low = "$hostname $meta".lowercase()
        return when {
            Regex("router|hub|gateway|virgin|asus|netgear|tplink|unifi|mikrotik|fritz").containsMatchIn(low) -> DeviceKind.ROUTER
            Regex("halo|server|nas|proxmox|synology|ollama|comfy|ai rig|truenas|ubuntu server").containsMatchIn(low) ||
                11434 in ports || 8188 in ports || 5000 in ports -> DeviceKind.SERVER
            Regex("android|iphone|ipad|pixel|galaxy|samsung|oneplus|xiaomi|phone|ax-02|ios").containsMatchIn(low) ||
                62078 in ports || 5555 in ports -> DeviceKind.PHONE
            Regex("laptop|probook|thinkpad|macbook|notebook|ax-03|kali|hp inc").containsMatchIn(low) -> DeviceKind.LAPTOP
            Regex("desktop|pc|workstation|ax-01|windows|ryzen|gaming").containsMatchIn(low) ||
                3389 in ports || 445 in ports || 135 in ports -> DeviceKind.PC
            else -> DeviceKind.UNKNOWN
        }
    }

    // ------------------------------------------------------------------------
    // [3] -> [W] WAKE-ON-LAN
    // ------------------------------------------------------------------------
    suspend fun sendWakeOnLan(macInput: String, broadcastIp: String): String = withContext(Dispatchers.IO) {
        val hex = macInput.replace(Regex("[^0-9A-Fa-f]"), "")
        if (hex.length != 12) return@withContext "ERR: Invalid MAC address (need 12 hex digits)."
        val macBytes = ByteArray(6) { i -> hex.substring(i * 2, i * 2 + 2).toInt(16).toByte() }
        val magic = ByteArray(102)
        for (i in 0 until 6) magic[i] = 0xFF.toByte()
        for (i in 0 until 16) System.arraycopy(macBytes, 0, magic, 6 + i * 6, 6)

        val targets = listOf(broadcastIp.ifBlank { "255.255.255.255" }, "255.255.255.255").distinct()
        return@withContext try {
            DatagramSocket().use { sock ->
                sock.broadcast = true
                for (t in targets) {
                    val addr = InetAddress.getByName(t)
                    sock.send(DatagramPacket(magic, magic.size, addr, 9))
                    sock.send(DatagramPacket(magic, magic.size, addr, 7))
                }
            }
            "[:D] Sent 102-byte WoL Magic Packet to $macInput via ${targets.joinToString(", ")} (UDP 9/7)."
        } catch (e: Exception) {
            "ERR: ${e.message}"
        }
    }

    // ------------------------------------------------------------------------
    // [4] NETWORK DIAGNOSTIC TROUBLESHOOTER
    // ------------------------------------------------------------------------
    suspend fun runTroubleshooter(context: Context): TroubleshootReport = withContext(Dispatchers.IO) {
        val info = getIpWifiInfo(context)
        val notes = mutableListOf<String>()
        if (info.transport == "Offline") notes.add("CRITICAL: No active network transport detected.")
        if (info.localIpv4.startsWith("169.254.")) notes.add("CRITICAL: APIPA address detected (DHCP failure).")
        if (info.gateway == "N/A") notes.add("WARN: No IPv4 default gateway found.")

        val gwMs = if (info.gateway != "N/A") {
            val t0 = System.nanoTime()
            val ok = runCatching { InetAddress.getByName(info.gateway).isReachable(1200) }.getOrDefault(false) ||
                tcpProbe(info.gateway, 80, 700) || tcpProbe(info.gateway, 53, 700)
            if (ok) (System.nanoTime() - t0) / 1e6 else -1.0
        } else -1.0
        if (gwMs < 0 && info.gateway != "N/A") notes.add("WARN: Gateway ${info.gateway} did not reply to ping/TCP.")

        val dnsGoogleIp = runCatching { InetAddress.getByName("dns.google").hostAddress ?: "" }.getOrDefault("")
        val dnsCfOk = runCatching { InetAddress.getByName("cloudflare.com").hostAddress != null }.getOrDefault(false)
        if (dnsGoogleIp.isBlank()) notes.add("CRITICAL: DNS resolution failed for dns.google.")

        val httpsMs = run {
            val t0 = System.nanoTime()
            val ok = tcpProbe("1.1.1.1", 443, 1500)
            if (ok) (System.nanoTime() - t0) / 1e6 else -1.0
        }
        if (httpsMs < 0) notes.add("CRITICAL: External HTTPS (1.1.1.1:443) unreachable.")
        if (notes.isEmpty()) notes.add("[:D] All core network diagnostics passed.")

        TroubleshootReport(
            transport = info.transport,
            localIp = info.localIpv4,
            gatewayIp = info.gateway,
            gatewayOk = gwMs >= 0,
            gatewayMs = gwMs,
            dnsGoogleOk = dnsGoogleIp.isNotBlank(),
            dnsGoogleIp = dnsGoogleIp,
            dnsCfOk = dnsCfOk,
            httpsOk = httpsMs >= 0,
            httpsMs = httpsMs,
            notes = notes
        )
    }

    // ------------------------------------------------------------------------
    // [5] CLOUDFLARE BANDWIDTH TEST
    // ------------------------------------------------------------------------
    suspend fun runSpeedTest(onProgress: (String, Float) -> Unit): SpeedTestResult = withContext(Dispatchers.IO) {
        try {
            onProgress("Measuring latency (1.1.1.1:443)...", 0.1f)
            val lats = mutableListOf<Double>()
            repeat(4) {
                val ms = probeSingleLatency("1.1.1.1", 443)
                if (ms >= 0) lats.add(ms)
            }
            val avgLat = if (lats.isNotEmpty()) lats.average() else -1.0

            onProgress("Downloading 25 MB from Cloudflare...", 0.25f)
            val dlBytes = 25_000_000L
            val dlConn = (URL("https://speed.cloudflare.com/__down?bytes=$dlBytes").openConnection() as HttpURLConnection).apply {
                connectTimeout = 10_000
                readTimeout = 20_000
                setRequestProperty("User-Agent", "NovaNET/2.5-Android")
            }
            val tDl0 = System.nanoTime()
            var dlRead = 0L
            BufferedInputStream(dlConn.inputStream).use { ins ->
                val buf = ByteArray(65536)
                while (true) {
                    val n = ins.read(buf)
                    if (n <= 0) break
                    dlRead += n
                    val frac = 0.25f + (dlRead.toFloat() / dlBytes.toFloat()).coerceIn(0f, 1f) * 0.40f
                    onProgress("Downloading: ${dlRead / 1_000_000} / 25 MB", frac)
                }
            }
            val dlSec = max((System.nanoTime() - tDl0) / 1e9, 0.05)
            val dlMbps = (dlRead * 8.0) / 1e6 / dlSec
            dlConn.disconnect()

            onProgress("Uploading 10 MB to Cloudflare...", 0.70f)
            val ulTotal = 10_000_000
            val ulConn = (URL("https://speed.cloudflare.com/__up").openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                doOutput = true
                connectTimeout = 10_000
                readTimeout = 20_000
                setFixedLengthStreamingMode(ulTotal)
                setRequestProperty("User-Agent", "NovaNET/2.5-Android")
                setRequestProperty("Content-Type", "application/octet-stream")
            }
            val tUl0 = System.nanoTime()
            val chunk = ByteArray(65536)
            var ulSent = 0
            ulConn.outputStream.use { os ->
                while (ulSent < ulTotal) {
                    val w = minOf(chunk.size, ulTotal - ulSent)
                    os.write(chunk, 0, w)
                    ulSent += w
                    val frac = 0.70f + (ulSent.toFloat() / ulTotal.toFloat()).coerceIn(0f, 1f) * 0.28f
                    onProgress("Uploading: ${ulSent / 1_000_000} / 10 MB", frac)
                }
                os.flush()
            }
            runCatching { ulConn.responseCode }
            val ulSec = max((System.nanoTime() - tUl0) / 1e9, 0.05)
            val ulMbps = (ulSent * 8.0) / 1e6 / ulSec
            ulConn.disconnect()

            onProgress("Complete", 1.0f)
            SpeedTestResult(avgLat, dlMbps, ulMbps)
        } catch (e: Exception) {
            SpeedTestResult(-1.0, 0.0, 0.0, e.message ?: "Speed test failed")
        }
    }

    // ------------------------------------------------------------------------
    // [6] LIVE LATENCY & TRAFFIC HELPERS
    // ------------------------------------------------------------------------
    suspend fun probeSingleLatency(target: String, tcpPort: Int?): Double = withContext(Dispatchers.IO) {
        val t0 = System.nanoTime()
        if (tcpPort != null && tcpPort in 1..65535) {
            return@withContext if (tcpProbe(target, tcpPort, 900)) (System.nanoTime() - t0) / 1e6 else -1.0
        }
        // Try system ping first for true ICMP RTT; fall back to isReachable
        try {
            val proc = ProcessBuilder("/system/bin/ping", "-c", "1", "-W", "1", target)
                .redirectErrorStream(true).start()
            val out = proc.inputStream.bufferedReader().readText()
            val rc = proc.waitFor()
            val m = Regex("time=([\\d.]+)").find(out)
            if (rc == 0 && m != null) return@withContext m.groupValues[1].toDouble()
        } catch (_: Exception) {}
        val t1 = System.nanoTime()
        if (runCatching { InetAddress.getByName(target).isReachable(900) }.getOrDefault(false)) {
            (System.nanoTime() - t1) / 1e6
        } else -1.0
    }

    fun getDeviceTrafficBytes(): Long {
        val rx = TrafficStats.getTotalRxBytes()
        val tx = TrafficStats.getTotalTxBytes()
        if (rx < 0 || tx < 0) return 0L
        return rx + tx
    }

    // ------------------------------------------------------------------------
    // [7] LOCAL AI API / TTFT / TOK/S PROBE
    // ------------------------------------------------------------------------
    suspend fun probeLocalAi(
        host: String,
        runInferenceBench: Boolean,
        onStatus: (String) -> Unit
    ): List<AiEndpointResult> = withContext(Dispatchers.IO) {
        onStatus("Scanning 10 standard AI ports on $host...")
        val open = coroutineScope {
            AI_PORTS.map { (port, name) ->
                async { if (tcpProbe(host, port, 420)) port to name else null }
            }.awaitAll().filterNotNull()
        }
        if (open.isEmpty()) return@withContext emptyList()

        open.map { (port, name) ->
            onStatus("Probing $name ($host:$port)...")
            when (port) {
                8188 -> {
                    val stats = httpGet("http://$host:$port/system_stats", 1500)
                    val queue = httpGet("http://$host:$port/queue", 1500)
                    val dev = Regex("\"name\"\\s*:\\s*\"([^\"]+)\"").find(stats)?.groupValues?.get(1) ?: "GPU Online"
                    val qRunning = if (queue.contains("queue_running")) "Queue API OK" else "Listening"
                    AiEndpointResult(port, name, "ONLINE", "$dev | $qRunning")
                }
                7860 -> {
                    val prog = httpGet("http://$host:$port/sdapi/v1/progress", 1500)
                    val opts = httpGet("http://$host:$port/sdapi/v1/options", 1500)
                    val ckpt = Regex("\"sd_model_checkpoint\"\\s*:\\s*\"([^\"]+)\"").find(opts)?.groupValues?.get(1) ?: "Forge/A1111 Ready"
                    val pct = Regex("\"progress\"\\s*:\\s*([\\d.]+)").find(prog)?.groupValues?.get(1)?.toDoubleOrNull()?.times(100)?.roundToInt() ?: 0
                    AiEndpointResult(port, name, "ONLINE", "Model: $ckpt | Progress: $pct%")
                }
                11434 -> {
                    val ps = httpGet("http://$host:$port/api/ps", 1500)
                    val tags = httpGet("http://$host:$port/api/tags", 1500)
                    val loaded = Regex("\"name\"\\s*:\\s*\"([^\"]+)\"").findAll(ps).map { it.groupValues[1] }.distinct().toList()
                    val avail = Regex("\"name\"\\s*:\\s*\"([^\"]+)\"").findAll(tags).map { it.groupValues[1] }.distinct().take(6).toList()
                    val detail = buildString {
                        if (loaded.isNotEmpty()) append("Loaded: ${loaded.joinToString(", ")}")
                        else if (avail.isNotEmpty()) append("Installed: ${avail.take(3).joinToString(", ")}")
                        else append("Ollama API Ready")
                    }
                    var ttft: Double? = null
                    var tps: Double? = null
                    val testModel = loaded.firstOrNull() ?: avail.firstOrNull()
                    if (runInferenceBench && testModel != null) {
                        onStatus("Benchmarking $testModel on $host:$port...")
                        val bench = benchmarkOpenAiChat(host, port, testModel)
                        ttft = bench.first
                        tps = bench.second
                    }
                    AiEndpointResult(port, name, "ONLINE", detail, avail, ttft, tps)
                }
                else -> {
                    val mJson = httpGet("http://$host:$port/v1/models", 1500)
                    val models = Regex("\"id\"\\s*:\\s*\"([^\"]+)\"").findAll(mJson).map { it.groupValues[1] }.distinct().take(5).toList()
                    var ttft: Double? = null
                    var tps: Double? = null
                    if (runInferenceBench && models.isNotEmpty()) {
                        onStatus("Benchmarking ${models.first()} on $host:$port...")
                        val bench = benchmarkOpenAiChat(host, port, models.first())
                        ttft = bench.first
                        tps = bench.second
                    }
                    AiEndpointResult(
                        port = port,
                        serviceName = name,
                        status = "ONLINE",
                        details = if (models.isNotEmpty()) "Models: ${models.joinToString(", ")}" else "TCP Open",
                        models = models,
                        ttftMs = ttft,
                        tokPerSec = tps
                    )
                }
            }
        }
    }

    private fun benchmarkOpenAiChat(host: String, port: Int, model: String): Pair<Double?, Double?> {
        return try {
            val payload = """{"model":"$model","messages":[{"role":"user","content":"Reply with 12 words about networking."}],"max_tokens":32,"stream":true}"""
            val conn = (URL("http://$host:$port/v1/chat/completions").openConnection() as HttpURLConnection).apply {
                requestMethod = "POST"
                doOutput = true
                connectTimeout = 5000
                readTimeout = 20_000
                setRequestProperty("Content-Type", "application/json")
            }
            val t0 = System.nanoTime()
            conn.outputStream.use { it.write(payload.toByteArray(StandardCharsets.UTF_8)) }
            var firstTokNs: Long? = null
            var chunks = 0
            conn.inputStream.bufferedReader().useLines { lines ->
                for (ln in lines) {
                    if (ln.startsWith("data:") && !ln.contains("[DONE]")) {
                        if (firstTokNs == null) firstTokNs = System.nanoTime()
                        chunks++
                    }
                }
            }
            val totalSec = max((System.nanoTime() - (firstTokNs ?: t0)) / 1e9, 0.05)
            val ttftMs = firstTokNs?.let { (it - t0) / 1e6 }
            val tps = if (chunks > 1) chunks / totalSec else null
            conn.disconnect()
            ttftMs to tps
        } catch (_: Exception) { null to null }
    }

    // ------------------------------------------------------------------------
    // [8] LAN PEER BENCHMARK (TCP 52010 — WIRE-COMPATIBLE WITH WINDOWS & LINUX)
    // ------------------------------------------------------------------------
    suspend fun runLanSender(peer: String, onProgress: (Float) -> Unit): PeerBenchResult = withContext(Dispatchers.IO) {
        val total = 64L * 1024L * 1024L
        try {
            Socket().use { s ->
                s.connect(InetSocketAddress(peer, 52010), 5000)
                s.soTimeout = 15_000
                val chunk = ByteArray(65536) { 0x4E }
                val os = s.getOutputStream()
                val t0 = System.nanoTime()
                var sent = 0L
                while (sent < total) {
                    os.write(chunk)
                    sent += chunk.size
                    if (sent % (1024 * 1024) == 0L) onProgress(sent.toFloat() / total.toFloat())
                }
                os.flush()
                val dt = max((System.nanoTime() - t0) / 1e9, 0.01)
                PeerBenchResult("SENDER", peer, sent, dt, (sent * 8.0) / 1e6 / dt)
            }
        } catch (e: Exception) {
            PeerBenchResult("SENDER", peer, 0, 0.0, 0.0, e.message ?: "Connection failed")
        }
    }

    suspend fun runLanReceiver(onStatus: (String) -> Unit): PeerBenchResult = withContext(Dispatchers.IO) {
        var srv: ServerSocket? = null
        try {
            srv = ServerSocket(52010).apply { reuseAddress = true; soTimeout = 45_000 }
            onStatus("Listening on TCP 52010 (up to 45s)...")
            val conn = srv.accept()
            val peer = conn.inetAddress.hostAddress ?: "peer"
            onStatus("Receiving stream from $peer...")
            val t0 = System.nanoTime()
            var total = 0L
            conn.use { c ->
                val buf = ByteArray(65536)
                val ins = c.getInputStream()
                while (true) {
                    val n = ins.read(buf)
                    if (n <= 0) break
                    total += n
                }
            }
            val dt = max((System.nanoTime() - t0) / 1e9, 0.01)
            PeerBenchResult("RECEIVER", peer, total, dt, (total * 8.0) / 1e6 / dt)
        } catch (e: Exception) {
            PeerBenchResult("RECEIVER", "-", 0, 0.0, 0.0, e.message ?: "Timed out waiting for peer")
        } finally {
            runCatching { srv?.close() }
        }
    }

    suspend fun runLanJitter(peer: String, onProgress: (Int, Int) -> Unit): JitterResult = withContext(Dispatchers.IO) {
        val count = 20
        val samples = mutableListOf<Double>()
        for (i in 1..count) {
            val ms = probeSingleLatency(peer, null)
            if (ms >= 0) samples.add(ms)
            onProgress(i, count)
        }
        val loss = ((count - samples.size) * 100.0) / count
        val min = samples.minOrNull() ?: 0.0
        val max = samples.maxOrNull() ?: 0.0
        val avg = if (samples.isNotEmpty()) samples.average() else 0.0
        val jitter = if (samples.size >= 2) {
            samples.zipWithNext { a, b -> abs(b - a) }.average()
        } else 0.0
        JitterResult(peer, count, samples.size, loss, min, avg, max, jitter)
    }

    // ------------------------------------------------------------------------
    // [A] LAN AI AGENT SWEEP
    // ------------------------------------------------------------------------
    suspend fun runLanAiSweep(
        knownHosts: List<DiscoveredHost>,
        favLabels: Map<String, String>,
        onProgress: (String) -> Unit
    ): List<LanAiHit> = withContext(Dispatchers.IO) {
        val targets = linkedMapOf<String, String>()
        knownHosts.forEach { targets[it.ip] = it.hostname }
        favLabels.forEach { (ip, lbl) -> if (ip.count { it == '.' } == 3) targets[ip] = lbl }
        if (targets.isEmpty()) return@withContext emptyList()

        onProgress("Probing ${targets.size} hosts across 10 AI ports...")
        val sem = Semaphore(40)
        coroutineScope {
            targets.entries.flatMap { (ip, label) ->
                AI_PORTS.map { (port, svc) ->
                    async {
                        sem.withPermit {
                            if (!tcpProbe(ip, port, 320)) return@withPermit null
                            val modelHint = when (port) {
                                11434 -> {
                                    val j = httpGet("http://$ip:$port/api/ps", 900).ifBlank {
                                        httpGet("http://$ip:$port/api/tags", 900)
                                    }
                                    Regex("\"name\"\\s*:\\s*\"([^\"]+)\"").findAll(j).map { it.groupValues[1] }.take(3).joinToString(", ")
                                }
                                8188 -> if (httpGet("http://$ip:$port/system_stats", 900).contains("system")) "ComfyUI Ready" else ""
                                else -> {
                                    val j = httpGet("http://$ip:$port/v1/models", 900)
                                    Regex("\"id\"\\s*:\\s*\"([^\"]+)\"").findAll(j).map { it.groupValues[1] }.take(3).joinToString(", ")
                                }
                            }
                            LanAiHit(ip, label, port, svc, modelHint.ifBlank { "Active" })
                        }
                    }
                }
            }.awaitAll().filterNotNull().sortedWith(compareBy({ it.ip }, { it.port }))
        }
    }

    // ------------------------------------------------------------------------
    // [B] PORT SWEEPER
    // ------------------------------------------------------------------------
    suspend fun sweepPorts(
        target: String,
        startPort: Int,
        endPort: Int,
        quickMode: Boolean,
        onProgress: (Int, Int) -> Unit
    ): List<PortSweepHit> = withContext(Dispatchers.IO) {
        val portList = if (quickMode) {
            QUICK_PORTS.map { it.first }
        } else {
            val s = startPort.coerceIn(1, 65535)
            val e = endPort.coerceIn(s, minOf(65535, s + 2000))
            (s..e).toList()
        }
        val svcMap = QUICK_PORTS.toMap()
        val done = AtomicInteger(0)
        val sem = Semaphore(64)
        coroutineScope {
            portList.map { port ->
                async {
                    sem.withPermit {
                        val open = tcpProbe(target, port, 280)
                        val cur = done.incrementAndGet()
                        if (cur % 10 == 0 || cur == portList.size) onProgress(cur, portList.size)
                        if (!open) return@withPermit null
                        val banner = if (port in listOf(21, 22, 25, 110, 143)) grabTcpBanner(target, port, 300) else ""
                        PortSweepHit(port, svcMap[port] ?: "TCP", banner)
                    }
                }
            }.awaitAll().filterNotNull().sortedBy { it.port }
        }
    }

    // ------------------------------------------------------------------------
    // LOW-LEVEL HELPERS
    // ------------------------------------------------------------------------
    private fun tcpProbe(host: String, port: Int, timeoutMs: Int): Boolean {
        return try {
            Socket().use { s ->
                s.connect(InetSocketAddress(host, port), timeoutMs)
                true
            }
        } catch (_: Exception) { false }
    }

    private fun httpGet(urlStr: String, timeoutMs: Int): String {
        return try {
            val conn = (URL(urlStr).openConnection() as HttpURLConnection).apply {
                connectTimeout = timeoutMs
                readTimeout = timeoutMs
                setRequestProperty("User-Agent", "NovaNET/2.5")
            }
            val text = conn.inputStream.bufferedReader().use { it.readText().take(8192) }
            conn.disconnect()
            text
        } catch (_: Exception) { "" }
    }
}
