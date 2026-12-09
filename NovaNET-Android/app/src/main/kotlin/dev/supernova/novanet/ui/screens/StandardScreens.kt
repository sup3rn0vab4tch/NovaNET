package dev.supernova.novanet.ui.screens

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import dev.supernova.novanet.data.FavoriteEntry
import dev.supernova.novanet.data.FavoritesStore
import dev.supernova.novanet.net.DeepHostResult
import dev.supernova.novanet.net.DeviceSpecs
import dev.supernova.novanet.net.DiscoveredHost
import dev.supernova.novanet.net.IpWifiSummary
import dev.supernova.novanet.net.NetworkEngine
import dev.supernova.novanet.net.SpeedTestResult
import dev.supernova.novanet.net.TroubleshootReport
import dev.supernova.novanet.ui.components.DeviceTopologyCard
import dev.supernova.novanet.ui.components.NovaButton
import dev.supernova.novanet.ui.components.NovaCard
import dev.supernova.novanet.ui.components.NovaKeyValue
import dev.supernova.novanet.ui.components.NovaOutlineButton
import dev.supernova.novanet.ui.components.NovaProgressBar
import dev.supernova.novanet.ui.components.NovaScreenHeader
import dev.supernova.novanet.ui.components.NovaTextField
import dev.supernova.novanet.ui.components.TargetFavoritesBar
import dev.supernova.novanet.ui.components.colorForKind
import dev.supernova.novanet.ui.components.delayColor
import dev.supernova.novanet.ui.theme.NovaBg
import dev.supernova.novanet.ui.theme.NovaBorder
import dev.supernova.novanet.ui.theme.NovaCyan
import dev.supernova.novanet.ui.theme.NovaGreen
import dev.supernova.novanet.ui.theme.NovaGrey
import dev.supernova.novanet.ui.theme.NovaHeader
import dev.supernova.novanet.ui.theme.NovaOrange
import dev.supernova.novanet.ui.theme.NovaPink
import dev.supernova.novanet.ui.theme.NovaPurple
import dev.supernova.novanet.ui.theme.NovaRedBright
import dev.supernova.novanet.ui.theme.NovaSubHdr
import dev.supernova.novanet.ui.theme.NovaSurface
import dev.supernova.novanet.ui.theme.NovaSurfaceHi
import dev.supernova.novanet.ui.theme.NovaText
import dev.supernova.novanet.ui.theme.NovaYellow
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import java.util.Locale
import kotlin.math.max

// ============================================================================
// [1] IP & WI-FI INFO
// ============================================================================
@Composable
fun IpInfoScreen(onBack: () -> Unit) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var summary by remember { mutableStateOf<IpWifiSummary?>(null) }

    fun load() { scope.launch { summary = NetworkEngine.getIpWifiInfo(ctx) } }
    LaunchedEffect(Unit) { load() }

    Column(Modifier.fillMaxSize().background(NovaBg)) {
        NovaScreenHeader("1", "IP / WI-FI ADAPTER INFO", onBack = onBack)
        Column(
            Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            val s = summary
            if (s == null) {
                Text("Querying Android network stack...", color = NovaPurple, fontFamily = FontFamily.Monospace)
            } else {
                NovaCard(title = "Active Connection") {
                    NovaKeyValue("Transport", s.transport, if (s.transport == "Offline") NovaRedBright else NovaGreen)
                    NovaKeyValue("Active Iface", s.activeIface, NovaCyan)
                    NovaKeyValue("IPv4 Address", s.localIpv4, NovaGreen)
                    NovaKeyValue("Default Gateway", s.gateway, NovaSubHdr)
                    NovaKeyValue("DNS Servers", s.dnsServers.joinToString(", ").ifBlank { "N/A" }, NovaCyan)
                    if (s.wifiLinkMbps > 0) {
                        NovaKeyValue("Wi-Fi Link Speed", "${s.wifiLinkMbps} Mbps", NovaGreen)
                        NovaKeyValue("Wi-Fi Frequency", "${s.wifiFreqMhz} MHz", NovaYellow)
                        NovaKeyValue("Wi-Fi Signal", "${s.wifiRssiDbm} dBm", if (s.wifiRssiDbm >= -65) NovaGreen else NovaOrange)
                    }
                }
                NovaCard(title = "All Active Interfaces (${s.adapters.size})") {
                    s.adapters.forEach { a ->
                        Column(
                            Modifier.fillMaxWidth()
                                .padding(vertical = 4.dp)
                                .background(NovaSurfaceHi, RoundedCornerShape(6.dp))
                                .padding(8.dp)
                        ) {
                            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                                Text(a.name, color = NovaCyan, fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                                Text(if (a.isUp) "UP  MTU:${a.mtu}" else "DOWN", color = if (a.isUp) NovaGreen else NovaGrey, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                            }
                            Text("IPv4: ${a.ipv4}${if (a.prefix > 0) "/${a.prefix}" else ""}", color = NovaText, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                            if (a.ipv6 != "-") {
                                Text("IPv6: ${a.ipv6}", color = NovaPurple, fontFamily = FontFamily.Monospace, fontSize = 10.sp)
                            }
                        }
                    }
                }
                Text(
                    "Note: Android 10+ hides hardware MAC addresses from non-system apps for privacy.",
                    color = NovaGrey, fontFamily = FontFamily.Monospace, fontSize = 10.sp
                )
                NovaButton("[R] Refresh Interfaces", onClick = { load() }, color = NovaCyan)
            }
        }
    }
}

// ============================================================================
// [2] DEVICE SPECIFICATIONS & STORAGE
// ============================================================================
@Composable
fun DeviceSpecsScreen(onBack: () -> Unit) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var specs by remember { mutableStateOf<DeviceSpecs?>(null) }

    fun load() { scope.launch { specs = NetworkEngine.getDeviceSpecs(ctx) } }
    LaunchedEffect(Unit) { load() }

    Column(Modifier.fillMaxSize().background(NovaBg)) {
        NovaScreenHeader("2", "DEVICE SPECS & STORAGE", onBack = onBack)
        Column(
            Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            val sp = specs
            if (sp == null) {
                Text("Reading hardware telemetry...", color = NovaPurple, fontFamily = FontFamily.Monospace)
            } else {
                NovaCard(title = "System & Hardware") {
                    NovaKeyValue("Device", "${sp.manufacturer} ${sp.model}", NovaCyan)
                    NovaKeyValue("Android OS", "Android ${sp.androidVersion} (API ${sp.apiLevel})", NovaGreen)
                    NovaKeyValue("SoC / Hardware", sp.soc, NovaSubHdr)
                    NovaKeyValue("CPU Cores", "${sp.cpuCores} cores", NovaYellow)
                    NovaKeyValue("Supported ABIs", sp.abis, NovaPurple)
                }
                NovaCard(title = "Memory & Internal Storage") {
                    val ramFrac = if (sp.ramTotalGb > 0) (sp.ramUsedGb / sp.ramTotalGb).toFloat() else 0f
                    NovaProgressBar(
                        progress = ramFrac,
                        label = String.format(Locale.US, "RAM: %.2f / %.2f GB", sp.ramUsedGb, sp.ramTotalGb)
                    )
                    Spacer(Modifier.height(10.dp))
                    val storFrac = if (sp.storageTotalGb > 0) (sp.storageUsedGb / sp.storageTotalGb).toFloat() else 0f
                    NovaProgressBar(
                        progress = storFrac,
                        label = String.format(Locale.US, "Storage: %.1f / %.1f GB", sp.storageUsedGb, sp.storageTotalGb)
                    )
                }
                NovaCard(title = "Battery & Thermal Telemetry") {
                    NovaKeyValue("Charge Level", "${sp.batteryPct}% (${sp.batteryStatus})", if (sp.batteryPct >= 30) NovaGreen else NovaRedBright)
                    NovaKeyValue("Battery Temp", String.format(Locale.US, "%.1f °C", sp.batteryTempC), if (sp.batteryTempC < 40.0) NovaCyan else NovaOrange)
                    NovaKeyValue("Voltage", "${sp.batteryVoltageMv} mV", NovaPurple)
                }
                NovaButton("[R] Refresh Telemetry", onClick = { load() }, color = NovaCyan)
            }
        }
    }
}

// ============================================================================
// [3] NETWORK DEVICES SWEEPER + [V] VISUAL MAP + [D] DEEP FINGERPRINT + [W] WOL
// ============================================================================
@Composable
fun NetworkSweeperScreen(
    favStore: FavoritesStore,
    cachedHosts: MutableList<DiscoveredHost>,
    onBack: () -> Unit
) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var subnetInput by remember { mutableStateOf("") }
    var activeSubnet by remember { mutableStateOf("") }
    var sweeping by remember { mutableStateOf(false) }
    var progress by remember { mutableFloatStateOf(0f) }
    var viewMode by remember { mutableStateOf("LIST") } // LIST, MAP, WOL
    var deepTarget by remember { mutableStateOf<DiscoveredHost?>(null) }
    var deepResult by remember { mutableStateOf<DeepHostResult?>(null) }
    var deepLoading by remember { mutableStateOf(false) }
    var tagHost by remember { mutableStateOf<DiscoveredHost?>(null) }
    var tagNameInput by remember { mutableStateOf("") }
    var wolMac by remember { mutableStateOf("") }
    var wolStatus by remember { mutableStateOf("") }

    fun runSweep() {
        if (sweeping) return
        sweeping = true
        progress = 0f
        scope.launch {
            val (base, hosts) = NetworkEngine.sweepSubnet(ctx, subnetInput, favStore.labelMap()) { done, tot ->
                progress = done.toFloat() / tot.toFloat()
            }
            activeSubnet = "$base.0/24"
            cachedHosts.clear()
            cachedHosts.addAll(hosts)
            sweeping = false
            progress = 1f
        }
    }

    fun runDeep(host: DiscoveredHost) {
        deepTarget = host
        deepResult = null
        deepLoading = true
        scope.launch {
            val res = NetworkEngine.deepFingerprintHost(host.ip, host.hostname)
            deepResult = res
            deepLoading = false
            val idx = cachedHosts.indexOfFirst { it.ip == host.ip }
            if (idx >= 0) {
                cachedHosts[idx] = cachedHosts[idx].copy(
                    hostname = res.bestHostname,
                    kind = if (cachedHosts[idx].isGateway) cachedHosts[idx].kind else res.kind,
                    osGuess = res.osGuess,
                    openPorts = res.openPorts.map { it.first },
                    info = buildString {
                        if (res.osGuess.isNotBlank()) append(res.osGuess)
                        if (res.openPorts.isNotEmpty()) append(" | Ports: ${res.openPorts.take(4).joinToString(",") { it.first.toString() }}")
                    }
                )
            }
        }
    }

    LaunchedEffect(Unit) {
        if (cachedHosts.isEmpty()) runSweep()
    }

    Column(Modifier.fillMaxSize().background(NovaBg)) {
        NovaScreenHeader("3", "NETWORK DEVICES SWEEPER", onBack = onBack)
        Column(
            Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            NovaCard(title = "Active /24 Subnet Sweep ${if (activeSubnet.isNotBlank()) "($activeSubnet)" else ""}") {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    NovaTextField(
                        value = subnetInput,
                        onValueChange = { subnetInput = it },
                        label = "Custom Subnet (optional)",
                        placeholder = "e.g. 192.168.0",
                        modifier = Modifier.weight(1f)
                    )
                    NovaButton(if (sweeping) "..." else "SWEEP", onClick = { runSweep() }, enabled = !sweeping, color = NovaPink)
                }
                if (sweeping) {
                    Spacer(Modifier.height(8.dp))
                    NovaProgressBar(progress, "Sweeping 254 LAN addresses...")
                }
                Spacer(Modifier.height(8.dp))
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    NovaOutlineButton("[L] List (${cachedHosts.size})", onClick = { viewMode = "LIST" }, color = if (viewMode == "LIST") NovaGreen else NovaSubHdr, modifier = Modifier.weight(1f))
                    NovaOutlineButton("[V] Visual Map", onClick = { viewMode = "MAP" }, color = if (viewMode == "MAP") NovaGreen else NovaCyan, modifier = Modifier.weight(1f))
                    NovaOutlineButton("[W] Wake-on-LAN", onClick = { viewMode = "WOL" }, color = if (viewMode == "WOL") NovaGreen else NovaYellow, modifier = Modifier.weight(1f))
                }
            }

            when (viewMode) {
                "LIST" -> {
                    NovaCard(title = "Discovered Devices (${cachedHosts.size})") {
                        if (cachedHosts.isEmpty()) {
                            Text("No hosts discovered yet. Tap SWEEP on Wi-Fi.", color = NovaGrey, fontFamily = FontFamily.Monospace, fontSize = 12.sp)
                        } else {
                            cachedHosts.forEach { h ->
                                Column(
                                    Modifier.fillMaxWidth()
                                        .padding(vertical = 4.dp)
                                        .background(NovaSurfaceHi, RoundedCornerShape(6.dp))
                                        .border(1.dp, colorForKind(h.kind).copy(alpha = 0.45f), RoundedCornerShape(6.dp))
                                        .padding(8.dp)
                                ) {
                                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                                        Text("[${h.id}] ${h.hostname}", color = colorForKind(h.kind), fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                                        Text(h.ip, color = NovaCyan, fontFamily = FontFamily.Monospace, fontWeight = FontWeight.SemiBold, fontSize = 12.sp)
                                    }
                                    Text("${h.kind.name} • ${h.info}", color = NovaPurple, fontFamily = FontFamily.Monospace, fontSize = 10.sp)
                                    Spacer(Modifier.height(6.dp))
                                    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                                        NovaOutlineButton("[D] Deep Scan", onClick = { runDeep(h) }, color = NovaCyan)
                                        NovaOutlineButton("[T] Tag / Pin", onClick = {
                                            tagHost = h
                                            tagNameInput = if (h.hostname == "Unknown") "" else h.hostname
                                        }, color = NovaGreen)
                                    }
                                }
                            }
                        }
                    }
                }
                "MAP" -> {
                    NovaCard(title = "[V] Visual Network Topology Map") {
                        Text("Tap any node to rename/tag & pin to Favorites.", color = NovaGrey, fontFamily = FontFamily.Monospace, fontSize = 10.sp)
                        Spacer(Modifier.height(8.dp))
                        val gw = cachedHosts.firstOrNull { it.isGateway }
                        val others = cachedHosts.filterNot { it.isGateway }
                        if (gw != null) {
                            Box(Modifier.fillMaxWidth(), contentAlignment = Alignment.Center) {
                                DeviceTopologyCard(
                                    host = gw,
                                    onClick = { tagHost = gw; tagNameInput = gw.hostname },
                                    modifier = Modifier.width(170.dp)
                                )
                            }
                            Text(
                                text = "         |\n   ------+------",
                                color = NovaSubHdr,
                                fontFamily = FontFamily.Monospace,
                                fontSize = 12.sp,
                                modifier = Modifier.align(Alignment.CenterHorizontally)
                            )
                        }
                        others.chunked(2).forEach { pair ->
                            Row(Modifier.fillMaxWidth().padding(vertical = 4.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                pair.forEach { node ->
                                    DeviceTopologyCard(
                                        host = node,
                                        onClick = { tagHost = node; tagNameInput = if (node.hostname == "Unknown") "" else node.hostname },
                                        modifier = Modifier.weight(1f)
                                    )
                                }
                                if (pair.size == 1) Spacer(Modifier.weight(1f))
                            }
                        }
                    }
                }
                "WOL" -> {
                    NovaCard(title = "[W] Wake-on-LAN Magic Packet") {
                        NovaTextField(
                            value = wolMac,
                            onValueChange = { wolMac = it },
                            label = "Target MAC Address",
                            placeholder = "AA:BB:CC:DD:EE:FF"
                        )
                        Spacer(Modifier.height(8.dp))
                        NovaButton("SEND MAGIC PACKET (UDP 9/7)", onClick = {
                            scope.launch {
                                val bcast = activeSubnet.substringBeforeLast(".").let {
                                    if (it.count { c -> c == '.' } == 2) "$it.255" else "255.255.255.255"
                                }
                                wolStatus = NetworkEngine.sendWakeOnLan(wolMac, bcast)
                            }
                        }, color = NovaYellow)
                        if (wolStatus.isNotBlank()) {
                            Spacer(Modifier.height(8.dp))
                            Text(wolStatus, color = if (wolStatus.startsWith("[:D]")) NovaGreen else NovaRedBright, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                        }
                    }
                }
            }
        }
    }

    // Deep Fingerprint Dialog
    if (deepTarget != null) {
        val t = deepTarget!!
        AlertDialog(
            onDismissRequest = { deepTarget = null },
            containerColor = NovaSurface,
            titleContentColor = NovaCyan,
            title = { Text("[D] Deep Scan: ${t.ip}", fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Bold, fontSize = 14.sp) },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    if (deepLoading) {
                        Text("Probing NBNS (137), mDNS (5353), rDNS & 19 TCP ports + banners...", color = NovaPurple, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                    } else {
                        val r = deepResult
                        if (r != null) {
                            NovaKeyValue("Best Name", r.bestHostname, NovaGreen)
                            NovaKeyValue("OS Guess", r.osGuess, NovaYellow)
                            if (r.nbnsName.isNotBlank()) NovaKeyValue("NetBIOS (137)", r.nbnsName, NovaCyan)
                            if (r.mdnsName.isNotBlank()) NovaKeyValue("mDNS (5353)", r.mdnsName, NovaCyan)
                            if (r.reverseDns.isNotBlank()) NovaKeyValue("Reverse DNS", r.reverseDns, NovaSubHdr)
                            if (r.sshBanner.isNotBlank()) NovaKeyValue("SSH Banner", r.sshBanner, NovaPurple)
                            if (r.httpTitle.isNotBlank()) NovaKeyValue("HTTP Title", r.httpTitle, NovaPurple)
                            if (r.httpServer.isNotBlank()) NovaKeyValue("HTTP Server", r.httpServer, NovaPurple)
                            Spacer(Modifier.height(4.dp))
                            Text(
                                "Open Ports: " + if (r.openPorts.isEmpty()) "None detected" else r.openPorts.joinToString(", ") { "${it.first}/${it.second}" },
                                color = NovaGreen, fontFamily = FontFamily.Monospace, fontSize = 11.sp
                            )
                        }
                    }
                }
            },
            confirmButton = {
                TextButton(onClick = { deepTarget = null }) {
                    Text("CLOSE", color = NovaPink, fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Bold)
                }
            }
        )
    }

    // Tag / Pin Device Dialog
    if (tagHost != null) {
        val h = tagHost!!
        AlertDialog(
            onDismissRequest = { tagHost = null },
            containerColor = NovaSurface,
            title = { Text("[T] Tag & Pin ${h.ip}", color = NovaHeader, fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Bold, fontSize = 14.sp) },
            text = {
                Column {
                    Text("Include keywords like PC, Laptop, Phone, Router, or HALO to pick the topology icon.", color = NovaGrey, fontFamily = FontFamily.Monospace, fontSize = 10.sp)
                    Spacer(Modifier.height(8.dp))
                    NovaTextField(value = tagNameInput, onValueChange = { tagNameInput = it }, label = "Friendly Hostname", placeholder = "e.g. AX-01 Desktop")
                }
            },
            confirmButton = {
                TextButton(onClick = {
                    val clean = tagNameInput.trim().ifEmpty { h.ip }
                    favStore.save(h.ip, clean, pinned = true)
                    val idx = cachedHosts.indexOfFirst { it.ip == h.ip }
                    if (idx >= 0) {
                        val old = cachedHosts[idx]
                        cachedHosts[idx] = old.copy(
                            hostname = clean,
                            kind = NetworkEngine.classifyKind(clean, old.osGuess, old.openPorts, old.isGateway, old.isLocal)
                        )
                    }
                    tagHost = null
                }) {
                    Text("SAVE & PIN", color = NovaGreen, fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Bold)
                }
            },
            dismissButton = {
                TextButton(onClick = { tagHost = null }) {
                    Text("CANCEL", color = NovaGrey, fontFamily = FontFamily.Monospace)
                }
            }
        )
    }
}

// ============================================================================
// [4] NETWORK TROUBLESHOOTER & DIAGNOSTICS
// ============================================================================
@Composable
fun TroubleshooterScreen(onBack: () -> Unit) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var report by remember { mutableStateOf<TroubleshootReport?>(null) }
    var running by remember { mutableStateOf(false) }

    fun run() {
        running = true
        scope.launch {
            report = NetworkEngine.runTroubleshooter(ctx)
            running = false
        }
    }
    LaunchedEffect(Unit) { run() }

    Column(Modifier.fillMaxSize().background(NovaBg)) {
        NovaScreenHeader("4", "NETWORK DIAGNOSTICS", onBack = onBack)
        Column(
            Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            val r = report
            if (running || r == null) {
                Text("Auditing link, gateway, DNS, and HTTPS reachability...", color = NovaPurple, fontFamily = FontFamily.Monospace)
            } else {
                NovaCard(title = "Connectivity Audit") {
                    NovaKeyValue("Active Transport", r.transport, if (r.transport == "Offline") NovaRedBright else NovaGreen)
                    NovaKeyValue("Local IPv4", r.localIp, NovaCyan)
                    NovaKeyValue(
                        "Gateway (${r.gatewayIp})",
                        if (r.gatewayOk) String.format(Locale.US, "OK (%.1f ms)", r.gatewayMs) else "UNREACHABLE",
                        if (r.gatewayOk) NovaGreen else NovaRedBright
                    )
                    NovaKeyValue(
                        "DNS (dns.google)",
                        if (r.dnsGoogleOk) "OK (${r.dnsGoogleIp})" else "FAILED",
                        if (r.dnsGoogleOk) NovaGreen else NovaRedBright
                    )
                    NovaKeyValue("DNS (cloudflare.com)", if (r.dnsCfOk) "OK" else "FAILED", if (r.dnsCfOk) NovaGreen else NovaRedBright)
                    NovaKeyValue(
                        "HTTPS (1.1.1.1:443)",
                        if (r.httpsOk) String.format(Locale.US, "OK (%.1f ms)", r.httpsMs) else "FAILED",
                        if (r.httpsOk) NovaGreen else NovaRedBright
                    )
                }
                NovaCard(title = "Diagnostic Findings") {
                    r.notes.forEach { n ->
                        val col = when {
                            n.startsWith("CRITICAL") -> NovaRedBright
                            n.startsWith("WARN") -> NovaOrange
                            else -> NovaGreen
                        }
                        Text(n, color = col, fontFamily = FontFamily.Monospace, fontSize = 12.sp, modifier = Modifier.padding(vertical = 2.dp))
                    }
                }
                NovaButton("[S] Re-Run Diagnostics", onClick = { run() }, color = NovaCyan)
            }
        }
    }
}

// ============================================================================
// [5] CLOUDFLARE SPEED TEST
// ============================================================================
@Composable
fun SpeedTestScreen(onBack: () -> Unit) {
    val scope = rememberCoroutineScope()
    var running by remember { mutableStateOf(false) }
    var status by remember { mutableStateOf("Ready to test against speed.cloudflare.com") }
    var progress by remember { mutableFloatStateOf(0f) }
    var result by remember { mutableStateOf<SpeedTestResult?>(null) }

    fun start() {
        if (running) return
        running = true
        result = null
        progress = 0.05f
        scope.launch {
            result = NetworkEngine.runSpeedTest { msg, frac ->
                status = msg
                progress = frac
            }
            running = false
        }
    }

    Column(Modifier.fillMaxSize().background(NovaBg)) {
        NovaScreenHeader("5", "NETWORK SPEED TEST", onBack = onBack)
        Column(
            Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            NovaCard(title = "Cloudflare Bandwidth Benchmark") {
                Text("Tests 4x latency (1.1.1.1:443), 25 MB download, and 10 MB upload.", color = NovaPurple, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                Spacer(Modifier.height(10.dp))
                if (running || progress > 0f) {
                    NovaProgressBar(progress, status)
                    Spacer(Modifier.height(10.dp))
                }
                NovaButton(if (running) "TESTING..." else "[T] RUN SPEED TEST", onClick = { start() }, enabled = !running, color = NovaPink)
            }
            result?.let { r ->
                NovaCard(title = "Speed Test Results") {
                    if (r.error != null) {
                        Text("ERR: ${r.error}", color = NovaRedBright, fontFamily = FontFamily.Monospace)
                    } else {
                        NovaKeyValue("Latency", if (r.latencyMs >= 0) String.format(Locale.US, "%.1f ms", r.latencyMs) else "N/A", delayColor(r.latencyMs))
                        NovaKeyValue("Download (25 MB)", String.format(Locale.US, "%.2f Mbps", r.downloadMbps), NovaGreen)
                        NovaKeyValue("Upload (10 MB)", String.format(Locale.US, "%.2f Mbps", r.uploadMbps), NovaCyan)
                    }
                }
            }
        }
    }
}

// ============================================================================
// [6] LIVE LATENCY & THROUGHPUT MONITOR (24-COL DUAL CANVAS GRAPH)
// ============================================================================
@Composable
fun LiveMonitorScreen(favStore: FavoritesStore, onBack: () -> Unit) {
    val favorites = remember { favStore.list() }
    var target by remember { mutableStateOf("1.1.1.1") }
    var portStr by remember { mutableStateOf("") }
    var active by remember { mutableStateOf(false) }

    val latHist = remember { mutableStateListOf<Double>() }
    val spdHist = remember { mutableStateListOf<Double>() }
    var sent by remember { mutableIntStateOf(0) }
    var lost by remember { mutableIntStateOf(0) }
    var peakMbps by remember { mutableDoubleStateOf(0.0) }

    LaunchedEffect(active, target, portStr) {
        if (!active) return@LaunchedEffect
        val tcpPort = portStr.trim().toIntOrNull()?.takeIf { it in 1..65535 }
        var prevBytes = NetworkEngine.getDeviceTrafficBytes()
        var prevNs = System.nanoTime()
        while (isActive && active) {
            val t0 = System.nanoTime()
            val ms = NetworkEngine.probeSingleLatency(target.trim().ifBlank { "1.1.1.1" }, tcpPort)
            sent++
            if (ms < 0) lost++
            val nowB = NetworkEngine.getDeviceTrafficBytes()
            val dt = max((System.nanoTime() - prevNs) / 1e9, 0.05)
            val mbps = (max(0L, nowB - prevBytes) * 8.0 / 1e6) / dt
            prevBytes = nowB
            prevNs = System.nanoTime()
            if (mbps > peakMbps) peakMbps = mbps

            latHist.add(ms)
            if (latHist.size > 24) latHist.removeAt(0)
            spdHist.add(mbps)
            if (spdHist.size > 24) spdHist.removeAt(0)

            val elapsedMs = (System.nanoTime() - t0) / 1_000_000L
            if (elapsedMs < 1000L) delay(1000L - elapsedMs)
        }
    }

    val validLat = latHist.filter { it >= 0 }
    val lastMs = latHist.lastOrNull() ?: -1.0
    val avgMs = if (validLat.isNotEmpty()) validLat.average() else 0.0
    val maxMs = validLat.maxOrNull() ?: 0.0
    val lossPct = if (sent > 0) (lost * 100.0) / sent else 0.0
    val lastMbps = spdHist.lastOrNull() ?: 0.0

    Column(Modifier.fillMaxSize().background(NovaBg)) {
        NovaScreenHeader("6", "LIVE LATENCY & THROUGHPUT", onBack = onBack)
        Column(
            Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            NovaCard(title = "Monitor Target") {
                TargetFavoritesBar(favorites) { target = it }
                Spacer(Modifier.height(6.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    NovaTextField(target, { target = it }, "Target IP/Host", Modifier.weight(0.65f))
                    NovaTextField(portStr, { portStr = it }, "TCP Port", Modifier.weight(0.35f), placeholder = "ICMP")
                }
                Spacer(Modifier.height(8.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    NovaButton(
                        text = if (active) "[Q] STOP" else "[S] START LIVE",
                        onClick = {
                            if (!active) favStore.save(target, "Recent", pinned = false)
                            active = !active
                        },
                        color = if (active) NovaRedBright else NovaGreen
                    )
                    NovaOutlineButton("[R] Reset", onClick = {
                        latHist.clear(); spdHist.clear(); sent = 0; lost = 0; peakMbps = 0.0
                    }, color = NovaSubHdr)
                }
            }

            NovaCard(title = "Delay Graph (24 Samples • ${if (portStr.toIntOrNull() != null) "TCP:$portStr" else "ICMP"})") {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text(
                        if (lastMs >= 0) String.format(Locale.US, "Last: %.1f ms", lastMs) else "Last: --",
                        color = if (lastMs >= 0) delayColor(lastMs) else NovaGrey,
                        fontFamily = FontFamily.Monospace, fontSize = 11.sp, fontWeight = FontWeight.Bold
                    )
                    Text(String.format(Locale.US, "Avg: %.1f ms", avgMs), color = NovaCyan, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                    Text(String.format(Locale.US, "Loss: %.1f%%", lossPct), color = if (lossPct > 0) NovaRedBright else NovaGreen, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                }
                Spacer(Modifier.height(8.dp))
                val lCeil = max(50.0, ((maxMs.toInt() / 10) + 1) * 10.0)
                Canvas(
                    Modifier.fillMaxWidth().height(110.dp).background(NovaBg, RoundedCornerShape(6.dp)).border(1.dp, NovaBorder, RoundedCornerShape(6.dp)).padding(6.dp)
                ) {
                    val cols = 24
                    val gap = 4.dp.toPx()
                    val barW = (size.width - gap * (cols - 1)) / cols
                    for (i in 0 until cols) {
                        val x = i * (barW + gap)
                        drawRect(NovaSurfaceHi, Offset(x, 0f), Size(barW, size.height))
                        val idx = i - (cols - latHist.size)
                        if (idx >= 0) {
                            val v = latHist[idx]
                            if (v < 0) {
                                drawRect(NovaRedBright, Offset(x, size.height - 10.dp.toPx()), Size(barW, 10.dp.toPx()))
                            } else {
                                val h = ((v / lCeil).toFloat().coerceIn(0.08f, 1f)) * size.height
                                drawRect(delayColor(v), Offset(x, size.height - h), Size(barW, h))
                            }
                        }
                    }
                }
            }

            NovaCard(title = "Live Device Throughput (Mbps)") {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text(String.format(Locale.US, "Live: %.2f Mbps", lastMbps), color = NovaGreen, fontFamily = FontFamily.Monospace, fontSize = 11.sp, fontWeight = FontWeight.Bold)
                    Text(String.format(Locale.US, "Peak: %.2f Mbps", peakMbps), color = NovaCyan, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                    Text("Samples: $sent", color = NovaYellow, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                }
                Spacer(Modifier.height(8.dp))
                val sCeil = max(10.0, ((peakMbps.toInt() / 10) + 1) * 10.0)
                Canvas(
                    Modifier.fillMaxWidth().height(95.dp).background(NovaBg, RoundedCornerShape(6.dp)).border(1.dp, NovaBorder, RoundedCornerShape(6.dp)).padding(6.dp)
                ) {
                    val cols = 24
                    val gap = 4.dp.toPx()
                    val barW = (size.width - gap * (cols - 1)) / cols
                    for (i in 0 until cols) {
                        val x = i * (barW + gap)
                        drawRect(NovaSurfaceHi, Offset(x, 0f), Size(barW, size.height))
                        val idx = i - (cols - spdHist.size)
                        if (idx >= 0 && spdHist[idx] > 0) {
                            val sv = spdHist[idx]
                            val h = ((sv / sCeil).toFloat().coerceIn(0.06f, 1f)) * size.height
                            val col = if (sv >= sCeil * 0.7) NovaGreen else if (sv >= sCeil * 0.3) NovaCyan else NovaPurple
                            drawRect(col, Offset(x, size.height - h), Size(barW, h))
                        }
                    }
                }
            }
        }
    }
}
