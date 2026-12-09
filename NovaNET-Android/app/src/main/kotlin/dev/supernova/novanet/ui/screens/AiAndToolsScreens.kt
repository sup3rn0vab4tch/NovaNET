package dev.supernova.novanet.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Checkbox
import androidx.compose.material3.CheckboxDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import dev.supernova.novanet.data.FavoriteEntry
import dev.supernova.novanet.data.FavoritesStore
import dev.supernova.novanet.net.AiEndpointResult
import dev.supernova.novanet.net.DiscoveredHost
import dev.supernova.novanet.net.JitterResult
import dev.supernova.novanet.net.LanAiHit
import dev.supernova.novanet.net.NetworkEngine
import dev.supernova.novanet.net.PeerBenchResult
import dev.supernova.novanet.net.PortSweepHit
import dev.supernova.novanet.ui.components.NovaButton
import dev.supernova.novanet.ui.components.NovaCard
import dev.supernova.novanet.ui.components.NovaKeyValue
import dev.supernova.novanet.ui.components.NovaOutlineButton
import dev.supernova.novanet.ui.components.NovaProgressBar
import dev.supernova.novanet.ui.components.NovaScreenHeader
import dev.supernova.novanet.ui.components.NovaTextField
import dev.supernova.novanet.ui.components.TargetFavoritesBar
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
import dev.supernova.novanet.ui.theme.NovaRedDark
import dev.supernova.novanet.ui.theme.NovaSubHdr
import dev.supernova.novanet.ui.theme.NovaSurface
import dev.supernova.novanet.ui.theme.NovaSurfaceHi
import dev.supernova.novanet.ui.theme.NovaText
import dev.supernova.novanet.ui.theme.NovaYellow
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.net.ServerSocket
import java.nio.charset.StandardCharsets
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

// ============================================================================
// [7] LOCAL AI API, TTFT & TOK/S PROBE
// ============================================================================
@Composable
fun AiProbeScreen(favStore: FavoritesStore, onBack: () -> Unit) {
    val scope = rememberCoroutineScope()
    val favorites = remember { favStore.list() }
    var host by remember { mutableStateOf(favorites.firstOrNull()?.ip ?: "192.168.0.30") }
    var runBench by remember { mutableStateOf(true) }
    var scanning by remember { mutableStateOf(false) }
    var status by remember { mutableStateOf("Target an AI rig (Ollama, LM Studio, ComfyUI, HALO, vLLM)") }
    var results by remember { mutableStateOf<List<AiEndpointResult>?>(null) }

    Column(Modifier.fillMaxSize().background(NovaBg)) {
        NovaScreenHeader("7", "LOCAL AI API & TOK/S PROBE", onBack = onBack)
        Column(
            Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            NovaCard(title = "Target AI Host") {
                TargetFavoritesBar(favorites) { host = it }
                Spacer(Modifier.height(6.dp))
                NovaTextField(host, { host = it }, "Host IP / Hostname", placeholder = "e.g. 192.168.0.30")
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Checkbox(
                        checked = runBench,
                        onCheckedChange = { runBench = it },
                        colors = CheckboxDefaults.colors(checkedColor = NovaPink, uncheckedColor = NovaSubHdr)
                    )
                    Text("Run live /v1/chat/completions TTFT & Tok/s test", color = NovaPurple, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                }
                NovaButton(
                    text = if (scanning) "PROBING..." else "[P] PROBE AI ENDPOINTS",
                    onClick = {
                        if (scanning || host.isBlank()) return@NovaButton
                        favStore.save(host, "Recent", pinned = false)
                        scanning = true
                        results = null
                        scope.launch {
                            results = NetworkEngine.probeLocalAi(host.trim(), runBench) { status = it }
                            scanning = false
                            status = "Scan finished."
                        }
                    },
                    enabled = !scanning,
                    color = NovaCyan
                )
                Spacer(Modifier.height(6.dp))
                Text(status, color = NovaGrey, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
            }

            results?.let { list ->
                NovaCard(title = "Detected AI Endpoints (${list.size})") {
                    if (list.isEmpty()) {
                        Text("No open AI ports found on $host (checked 11434, 1234, 9931, 8080, 8000, 5000, 5001, 3000, 8188, 7860).", color = NovaOrange, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                        Spacer(Modifier.height(4.dp))
                        Text("Tip: Make sure the AI server binds to 0.0.0.0 (not 127.0.0.1) and allows LAN firewall traffic.", color = NovaGrey, fontFamily = FontFamily.Monospace, fontSize = 10.sp)
                    } else {
                        list.forEach { ep ->
                            Column(
                                Modifier.fillMaxWidth().padding(vertical = 4.dp)
                                    .background(NovaSurfaceHi, RoundedCornerShape(6.dp))
                                    .border(1.dp, NovaCyan.copy(alpha = 0.5f), RoundedCornerShape(6.dp))
                                    .padding(8.dp)
                            ) {
                                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                                    Text("${ep.serviceName} (:${ep.port})", color = NovaCyan, fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                                    Text(ep.status, color = NovaGreen, fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Bold, fontSize = 11.sp)
                                }
                                Text(ep.details, color = NovaText, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                                if (ep.ttftMs != null || ep.tokPerSec != null) {
                                    Spacer(Modifier.height(4.dp))
                                    Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                                        ep.ttftMs?.let {
                                            Text(String.format(Locale.US, "TTFT: %.0f ms", it), color = NovaYellow, fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Bold, fontSize = 11.sp)
                                        }
                                        ep.tokPerSec?.let {
                                            Text(String.format(Locale.US, "Speed: %.1f tok/s", it), color = NovaGreen, fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Bold, fontSize = 11.sp)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

// ============================================================================
// [8] LAN PEER THROUGHPUT (TCP 52010) & JITTER BURST
// ============================================================================
@Composable
fun LanBenchScreen(favStore: FavoritesStore, onBack: () -> Unit) {
    val scope = rememberCoroutineScope()
    val favorites = remember { favStore.list() }
    var peer by remember { mutableStateOf(favorites.firstOrNull()?.ip ?: "192.168.0.30") }
    var busy by remember { mutableStateOf(false) }
    var status by remember { mutableStateOf("Wire-compatible with Windows & Linux NovaNET on TCP 52010.") }
    var progress by remember { mutableFloatStateOf(0f) }
    var benchResult by remember { mutableStateOf<PeerBenchResult?>(null) }
    var jitterResult by remember { mutableStateOf<JitterResult?>(null) }

    Column(Modifier.fillMaxSize().background(NovaBg)) {
        NovaScreenHeader("8", "LAN THROUGHPUT & JITTER", onBack = onBack)
        Column(
            Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            NovaCard(title = "Peer Target (TCP Port 52010)") {
                TargetFavoritesBar(favorites) { peer = it }
                Spacer(Modifier.height(6.dp))
                NovaTextField(peer, { peer = it }, "Peer IP (Windows / Linux NovaNET)", placeholder = "e.g. 192.168.0.30")
                Spacer(Modifier.height(8.dp))
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    NovaButton("[S] Send 64MB", onClick = {
                        if (busy || peer.isBlank()) return@NovaButton
                        favStore.save(peer, "Recent", pinned = false)
                        busy = true; benchResult = null; progress = 0f; status = "Streaming 64 MB to $peer:52010..."
                        scope.launch {
                            benchResult = NetworkEngine.runLanSender(peer.trim()) { progress = it }
                            busy = false; progress = 1f; status = "Sender finished."
                        }
                    }, enabled = !busy, color = NovaPink, modifier = Modifier.weight(1f))
                    NovaButton("[L] Receive", onClick = {
                        if (busy) return@NovaButton
                        busy = true; benchResult = null; progress = 0.5f
                        scope.launch {
                            benchResult = NetworkEngine.runLanReceiver { status = it }
                            busy = false; progress = 1f
                        }
                    }, enabled = !busy, color = NovaCyan, modifier = Modifier.weight(1f))
                }
                Spacer(Modifier.height(6.dp))
                NovaOutlineButton("[J] 20-Packet LAN Jitter & Loss Burst", onClick = {
                    if (busy || peer.isBlank()) return@NovaOutlineButton
                    favStore.save(peer, "Recent", pinned = false)
                    busy = true; jitterResult = null; progress = 0f; status = "Sending 20 jitter probes to $peer..."
                    scope.launch {
                        jitterResult = NetworkEngine.runLanJitter(peer.trim()) { d, t ->
                            progress = d.toFloat() / t.toFloat()
                            status = "Jitter probe $d / $t..."
                        }
                        busy = false; status = "Jitter burst complete."
                    }
                }, enabled = !busy, color = NovaYellow, modifier = Modifier.fillMaxWidth())
                Spacer(Modifier.height(8.dp))
                if (busy) NovaProgressBar(progress, status) else Text(status, color = NovaGrey, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
            }

            benchResult?.let { r ->
                NovaCard(title = "TCP 52010 Benchmark (${r.mode})") {
                    if (r.error != null) {
                        Text("ERR: ${r.error}", color = NovaRedBright, fontFamily = FontFamily.Monospace, fontSize = 12.sp)
                    } else {
                        NovaKeyValue("Peer", r.peer, NovaCyan)
                        NovaKeyValue("Transferred", String.format(Locale.US, "%.2f MB", r.bytesTransferred / (1024.0 * 1024.0)), NovaPurple)
                        NovaKeyValue("Elapsed", String.format(Locale.US, "%.2f s", r.elapsedSec), NovaYellow)
                        NovaKeyValue("Throughput", String.format(Locale.US, "%.2f Mbps", r.mbps), NovaGreen)
                    }
                }
            }

            jitterResult?.let { j ->
                NovaCard(title = "LAN Jitter & Loss (${j.peer})") {
                    NovaKeyValue("Packets", "${j.received} / ${j.sent} received", NovaCyan)
                    NovaKeyValue("Packet Loss", String.format(Locale.US, "%.1f%%", j.lossPct), if (j.lossPct > 0) NovaRedBright else NovaGreen)
                    NovaKeyValue("Min / Avg / Max", String.format(Locale.US, "%.1f / %.1f / %.1f ms", j.minMs, j.avgMs, j.maxMs), NovaYellow)
                    NovaKeyValue("Jitter (Avg Δ)", String.format(Locale.US, "%.2f ms", j.jitterMs), if (j.jitterMs < 5.0) NovaGreen else NovaOrange)
                }
            }
        }
    }
}

// ============================================================================
// [A] LAN AI AGENT SWEEP
// ============================================================================
@Composable
fun AiWatchdogScreen(
    favStore: FavoritesStore,
    cachedHosts: MutableList<DiscoveredHost>,
    onBack: () -> Unit
) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var scanning by remember { mutableStateOf(false) }
    var status by remember { mutableStateOf("Scans discovered LAN hosts + Favorites for Ollama/Qwen, ComfyUI/Flux, LM Studio, vLLM, HALO.") }
    var hits by remember { mutableStateOf<List<LanAiHit>?>(null) }

    Column(Modifier.fillMaxSize().background(NovaBg)) {
        NovaScreenHeader("A", "LAN AI AGENT SWEEP", onBack = onBack)
        Column(
            Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            NovaCard(title = "NovaNET x HALO — LAN AI Discovery") {
                Text(status, color = NovaPurple, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                Spacer(Modifier.height(8.dp))
                NovaButton(
                    text = if (scanning) "SWEEPING LAN AI PORTS..." else "[N] RUN LAN AI SWEEP",
                    onClick = {
                        if (scanning) return@NovaButton
                        scanning = true; hits = null
                        scope.launch {
                            if (cachedHosts.isEmpty()) {
                                status = "Running quick /24 host discovery first..."
                                val (_, h) = NetworkEngine.sweepSubnet(ctx, "", favStore.labelMap()) { _, _ -> }
                                cachedHosts.clear(); cachedHosts.addAll(h)
                            }
                            hits = NetworkEngine.runLanAiSweep(cachedHosts, favStore.labelMap()) { status = it }
                            scanning = false
                            status = "Checked ${cachedHosts.size} LAN hosts + saved Favorites."
                        }
                    },
                    enabled = !scanning,
                    color = NovaCyan
                )
            }

            hits?.let { list ->
                NovaCard(title = "Active LAN AI Nodes (${list.size})") {
                    if (list.isEmpty()) {
                        Text("No LAN AI endpoints responded on watched ports.", color = NovaOrange, fontFamily = FontFamily.Monospace, fontSize = 12.sp)
                    } else {
                        list.forEach { hit ->
                            Column(
                                Modifier.fillMaxWidth().padding(vertical = 4.dp)
                                    .background(NovaSurfaceHi, RoundedCornerShape(6.dp))
                                    .border(1.dp, NovaGreen.copy(alpha = 0.5f), RoundedCornerShape(6.dp))
                                    .padding(8.dp)
                            ) {
                                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                                    Text("${hit.label} (${hit.ip}:${hit.port})", color = NovaCyan, fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                                    Text(hit.service, color = NovaGreen, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                                }
                                Text("Models/Info: ${hit.models}", color = NovaYellow, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                            }
                        }
                    }
                }
            }
            Text(
                "Note: Inspecting other apps' private sockets/DNS cache requires root on Android; this module sweeps LAN AI services directly.",
                color = NovaGrey, fontFamily = FontFamily.Monospace, fontSize = 10.sp
            )
        }
    }
}

// ============================================================================
// [B] PORT SWEEPER & LIVE TCP LISTENER
// ============================================================================
@Composable
fun PortToolsScreen(favStore: FavoritesStore, onBack: () -> Unit) {
    val scope = rememberCoroutineScope()
    val favorites = remember { favStore.list() }
    var tab by remember { mutableStateOf("SWEEP") } // SWEEP, LISTEN

    // Sweeper state
    var target by remember { mutableStateOf(favorites.firstOrNull()?.ip ?: "192.168.0.1") }
    var rangeInput by remember { mutableStateOf("") }
    var sweeping by remember { mutableStateOf(false) }
    var progress by remember { mutableFloatStateOf(0f) }
    var hits by remember { mutableStateOf<List<PortSweepHit>?>(null) }

    // Listener state
    var listenPortStr by remember { mutableStateOf("8888") }
    var listening by remember { mutableStateOf(false) }
    var listenJob by remember { mutableStateOf<Job?>(null) }
    var serverSock by remember { mutableStateOf<ServerSocket?>(null) }
    val logs = remember { mutableStateListOf<String>() }

    fun stopListener() {
        listening = false
        runCatching { serverSock?.close() }
        serverSock = null
        listenJob?.cancel()
        listenJob = null
    }
    DisposableEffect(Unit) { onDispose { stopListener() } }

    Column(Modifier.fillMaxSize().background(NovaBg)) {
        NovaScreenHeader("B", "PORT SWEEPER & TCP LISTENER", isAdvanced = true, onBack = onBack)
        Column(
            Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                NovaOutlineButton("[S] Port Sweeper", onClick = { tab = "SWEEP" }, color = if (tab == "SWEEP") NovaGreen else NovaRedBright, modifier = Modifier.weight(1f))
                NovaOutlineButton("[L] TCP Listener", onClick = { tab = "LISTEN" }, color = if (tab == "LISTEN") NovaGreen else NovaCyan, modifier = Modifier.weight(1f))
            }

            if (tab == "SWEEP") {
                NovaCard(title = "Async TCP Port Sweeper", borderColor = NovaRedDark.copy(alpha = 0.6f)) {
                    TargetFavoritesBar(favorites) { target = it }
                    Spacer(Modifier.height(6.dp))
                    NovaTextField(target, { target = it }, "Target IP / Host")
                    Spacer(Modifier.height(6.dp))
                    NovaTextField(rangeInput, { rangeInput = it }, "Port Range (blank = 32-Port Quick AI/Svc)", placeholder = "e.g. 1-1024 (max 2000)")
                    Spacer(Modifier.height(8.dp))
                    NovaButton(
                        text = if (sweeping) "SWEEPING..." else "[S] START PORT SWEEP",
                        onClick = {
                            if (sweeping || target.isBlank()) return@NovaButton
                            favStore.save(target, "Recent", pinned = false)
                            sweeping = true; hits = null; progress = 0f
                            val quick = rangeInput.isBlank()
                            val parts = rangeInput.trim().split("-")
                            val sp = parts.getOrNull(0)?.toIntOrNull() ?: 1
                            val ep = parts.getOrNull(1)?.toIntOrNull() ?: sp
                            scope.launch {
                                hits = NetworkEngine.sweepPorts(target.trim(), sp, ep, quick) { d, t ->
                                    progress = d.toFloat() / t.toFloat()
                                }
                                sweeping = false; progress = 1f
                            }
                        },
                        enabled = !sweeping,
                        color = NovaRedBright
                    )
                    if (sweeping) {
                        Spacer(Modifier.height(8.dp))
                        NovaProgressBar(progress, "Probing TCP ports on $target...")
                    }
                }
                hits?.let { list ->
                    NovaCard(title = "Open TCP Ports (${list.size})") {
                        if (list.isEmpty()) {
                            Text("No open TCP ports detected.", color = NovaOrange, fontFamily = FontFamily.Monospace, fontSize = 12.sp)
                        } else {
                            list.forEach { h ->
                                Row(Modifier.fillMaxWidth().padding(vertical = 2.dp), horizontalArrangement = Arrangement.SpaceBetween) {
                                    Text("TCP ${h.port}", color = NovaGreen, fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Bold, fontSize = 12.sp)
                                    Text(if (h.banner.isNotBlank()) "${h.service} • ${h.banner.take(28)}" else h.service, color = NovaCyan, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                                }
                            }
                        }
                    }
                }
            } else {
                NovaCard(title = "Live TCP Port Listener (Port > 1024)", borderColor = NovaRedDark.copy(alpha = 0.6f)) {
                    NovaTextField(listenPortStr, { listenPortStr = it }, "Local TCP Port (1025-65535)")
                    Spacer(Modifier.height(8.dp))
                    NovaButton(
                        text = if (listening) "[Q] STOP LISTENER" else "[L] START LISTENER",
                        onClick = {
                            if (listening) {
                                stopListener()
                                logs.add(0, "[*] Listener stopped.")
                            } else {
                                val port = listenPortStr.trim().toIntOrNull()
                                if (port == null || port !in 1025..65535) {
                                    logs.add(0, "[ERR] Non-root Android requires ports 1025-65535.")
                                    return@NovaButton
                                }
                                listening = true
                                logs.add(0, "[:D] Binding 0.0.0.0:$port ...")
                                listenJob = scope.launch(Dispatchers.IO) {
                                    val fmt = SimpleDateFormat("HH:mm:ss", Locale.US)
                                    try {
                                        val srv = ServerSocket(port).apply { reuseAddress = true }
                                        serverSock = srv
                                        withContext(Dispatchers.Main) { logs.add(0, "[OK] Listening on TCP 0.0.0.0:$port") }
                                        while (isActive && listening) {
                                            val client = srv.accept()
                                            val remote = "${client.inetAddress.hostAddress}:${client.port}"
                                            client.soTimeout = 1200
                                            val buf = ByteArray(256)
                                            val n = runCatching { client.getInputStream().read(buf) }.getOrDefault(-1)
                                            val payload = if (n > 0) {
                                                String(buf, 0, n, StandardCharsets.UTF_8).replace(Regex("[^\\x20-\\x7E]"), ".").take(60)
                                            } else "(no payload)"
                                            runCatching { client.close() }
                                            withContext(Dispatchers.Main) {
                                                logs.add(0, "[${fmt.format(Date())}] $remote -> $payload")
                                                if (logs.size > 100) logs.removeAt(logs.lastIndex)
                                            }
                                        }
                                    } catch (e: Exception) {
                                        if (listening) {
                                            withContext(Dispatchers.Main) { logs.add(0, "[ERR] ${e.message}") }
                                        }
                                    } finally {
                                        withContext(Dispatchers.Main) { listening = false }
                                    }
                                }
                            }
                        },
                        color = if (listening) NovaRedBright else NovaGreen
                    )
                }
                NovaCard(title = "Incoming Connection Log (${logs.size})") {
                    if (logs.isEmpty()) {
                        Text("Waiting for connections...", color = NovaGrey, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                    } else {
                        logs.forEach { ln ->
                            Text(ln, color = if (ln.contains("[ERR]")) NovaRedBright else NovaCyan, fontFamily = FontFamily.Monospace, fontSize = 11.sp, modifier = Modifier.padding(vertical = 2.dp))
                        }
                    }
                }
            }
        }
    }
}

// ============================================================================
// [F] FAVORITES VAULT MANAGER
// ============================================================================
@Composable
fun FavoritesManagerScreen(favStore: FavoritesStore, onBack: () -> Unit) {
    var list by remember { mutableStateOf(favStore.list()) }
    var newIp by remember { mutableStateOf("") }
    var newLabel by remember { mutableStateOf("") }
    var editing by remember { mutableStateOf<FavoriteEntry?>(null) }
    var editIp by remember { mutableStateOf("") }
    var editLabel by remember { mutableStateOf("") }

    fun reload() { list = favStore.list() }

    Column(Modifier.fillMaxSize().background(NovaBg)) {
        NovaScreenHeader("F", "FAVORITES VAULT MANAGER", onBack = onBack)
        Column(
            Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            NovaCard(title = "Add / Pin Favorite Target") {
                NovaTextField(newLabel, { newLabel = it }, "Friendly Name", placeholder = "e.g. AX-01 Desktop")
                Spacer(Modifier.height(6.dp))
                NovaTextField(newIp, { newIp = it }, "IP Address or Hostname", placeholder = "e.g. 192.168.0.30")
                Spacer(Modifier.height(8.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    NovaButton("[A] PIN FAVORITE", onClick = {
                        if (newIp.isNotBlank()) {
                            favStore.save(newIp, newLabel, pinned = true)
                            newIp = ""; newLabel = ""; reload()
                        }
                    }, color = NovaGreen)
                    NovaOutlineButton("[C] Clear Recents", onClick = {
                        favStore.clearRecents(); reload()
                    }, color = NovaOrange)
                }
            }

            NovaCard(title = "Saved Targets (${list.size})") {
                if (list.isEmpty()) {
                    Text("No saved favorites yet. Add your rigs (AX-01, AX-03, HALO) above!", color = NovaGrey, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                } else {
                    list.forEach { fav ->
                        Row(
                            Modifier.fillMaxWidth().padding(vertical = 4.dp)
                                .background(NovaSurfaceHi, RoundedCornerShape(6.dp))
                                .padding(8.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.SpaceBetween
                        ) {
                            Column(Modifier.weight(1f)) {
                                Text(
                                    text = "${if (fav.pinned) "[PIN] " else "[REC] "}${fav.label}",
                                    color = if (fav.pinned) NovaGreen else NovaSubHdr,
                                    fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Bold, fontSize = 12.sp
                                )
                                Text(fav.ip, color = NovaCyan, fontFamily = FontFamily.Monospace, fontSize = 11.sp)
                            }
                            Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                                NovaOutlineButton("Edit", onClick = {
                                    editing = fav; editIp = fav.ip; editLabel = fav.label
                                }, color = NovaYellow)
                                NovaOutlineButton("Del", onClick = {
                                    favStore.delete(fav.ip); reload()
                                }, color = NovaRedBright)
                            }
                        }
                    }
                }
            }
        }
    }

    editing?.let { e ->
        AlertDialog(
            onDismissRequest = { editing = null },
            containerColor = NovaSurface,
            title = { Text("Edit Favorite", color = NovaHeader, fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Bold) },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    NovaTextField(editLabel, { editLabel = it }, "Friendly Name")
                    NovaTextField(editIp, { editIp = it }, "IP / Hostname")
                }
            },
            confirmButton = {
                TextButton(onClick = {
                    favStore.update(e.ip, editIp, editLabel, pinned = true)
                    editing = null; reload()
                }) { Text("SAVE", color = NovaGreen, fontFamily = FontFamily.Monospace, fontWeight = FontWeight.Bold) }
            },
            dismissButton = {
                TextButton(onClick = { editing = null }) { Text("CANCEL", color = NovaGrey, fontFamily = FontFamily.Monospace) }
            }
        )
    }
}
