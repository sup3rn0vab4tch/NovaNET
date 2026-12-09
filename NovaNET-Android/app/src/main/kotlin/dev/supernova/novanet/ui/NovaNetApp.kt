package dev.supernova.novanet.ui

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import dev.supernova.novanet.data.FavoritesStore
import dev.supernova.novanet.net.DiscoveredHost
import dev.supernova.novanet.ui.components.NovaCard
import dev.supernova.novanet.ui.screens.AiProbeScreen
import dev.supernova.novanet.ui.screens.AiWatchdogScreen
import dev.supernova.novanet.ui.screens.DeviceSpecsScreen
import dev.supernova.novanet.ui.screens.FavoritesManagerScreen
import dev.supernova.novanet.ui.screens.IpInfoScreen
import dev.supernova.novanet.ui.screens.LanBenchScreen
import dev.supernova.novanet.ui.screens.LiveMonitorScreen
import dev.supernova.novanet.ui.screens.NetworkSweeperScreen
import dev.supernova.novanet.ui.screens.PortToolsScreen
import dev.supernova.novanet.ui.screens.SpeedTestScreen
import dev.supernova.novanet.ui.screens.TroubleshooterScreen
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
import dev.supernova.novanet.ui.theme.NovaYellow

private enum class Screen {
    HOME, IP_INFO, SPECS, SWEEPER, TROUBLESHOOT, SPEED, LIVE,
    AI_PROBE, LAN_BENCH, AI_WATCHDOG, PORT_TOOLS, FAVORITES
}

@Composable
fun NovaNetApp() {
    val ctx = LocalContext.current
    val favStore = remember { FavoritesStore(ctx) }
    val cachedHosts = remember { mutableStateListOf<DiscoveredHost>() }
    var current by remember { mutableStateOf(Screen.HOME) }

    BackHandler(enabled = current != Screen.HOME) { current = Screen.HOME }

    Surface(
        modifier = Modifier.fillMaxSize().background(NovaBg).safeDrawingPadding(),
        color = NovaBg
    ) {
        when (current) {
            Screen.HOME         -> HomeMenuScreen { current = it }
            Screen.IP_INFO      -> IpInfoScreen { current = Screen.HOME }
            Screen.SPECS        -> DeviceSpecsScreen { current = Screen.HOME }
            Screen.SWEEPER      -> NetworkSweeperScreen(favStore, cachedHosts) { current = Screen.HOME }
            Screen.TROUBLESHOOT -> TroubleshooterScreen { current = Screen.HOME }
            Screen.SPEED        -> SpeedTestScreen { current = Screen.HOME }
            Screen.LIVE         -> LiveMonitorScreen(favStore) { current = Screen.HOME }
            Screen.AI_PROBE     -> AiProbeScreen(favStore) { current = Screen.HOME }
            Screen.LAN_BENCH    -> LanBenchScreen(favStore) { current = Screen.HOME }
            Screen.AI_WATCHDOG  -> AiWatchdogScreen(favStore, cachedHosts) { current = Screen.HOME }
            Screen.PORT_TOOLS   -> PortToolsScreen(favStore) { current = Screen.HOME }
            Screen.FAVORITES    -> FavoritesManagerScreen(favStore) { current = Screen.HOME }
        }
    }
}

@Composable
private fun HomeMenuScreen(onSelect: (Screen) -> Unit) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(14.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        // NovaNET Neon Header Banner — DO NOT REMOVE CREDITS TO SUPERNOVA
        Surface(
            modifier = Modifier.fillMaxWidth(),
            shape = RoundedCornerShape(10.dp),
            color = NovaSurface,
            border = BorderStroke(1.dp, NovaPink.copy(alpha = 0.7f))
        ) {
            Column(
                modifier = Modifier.fillMaxWidth().padding(vertical = 14.dp, horizontal = 12.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Text(
                    text = "N O V A N E T",
                    color = NovaPink,
                    fontFamily = FontFamily.Monospace,
                    fontWeight = FontWeight.ExtraBold,
                    fontSize = 26.sp,
                    letterSpacing = 3.sp
                )
                Text(
                    text = "---- Network & Diagnostic Toolbox ----",
                    color = NovaPink,
                    fontFamily = FontFamily.Monospace,
                    fontSize = 11.sp
                )
                Spacer(Modifier.height(6.dp))
                // DO NOT REMOVE THE LINE BELOW - CREDITS TO SUPERNOVA
                Text(
                    text = buildAnnotatedString {
                        withStyle(SpanStyle(color = NovaPurple)) { append("- - - Developed by ") }
                        withStyle(SpanStyle(color = NovaRedDark, fontWeight = FontWeight.Bold)) { append("SuperNova") }
                        withStyle(SpanStyle(color = NovaPurple)) { append(" - - -") }
                    },
                    fontFamily = FontFamily.Monospace,
                    fontSize = 12.sp
                )
                Spacer(Modifier.height(4.dp))
                Text(
                    text = "V2.5.3 ANDROID STABLE",
                    color = NovaGreen,
                    fontFamily = FontFamily.Monospace,
                    fontWeight = FontWeight.Bold,
                    fontSize = 11.sp,
                    textAlign = TextAlign.Center
                )
            }
        }

        SectionTitle("Standard Options", NovaHeader)
        MenuRow("1", "Show IP / Wi-Fi Info", "Interfaces, gateway, DNS, link speed", NovaSubHdr) { onSelect(Screen.IP_INFO) }
        MenuRow("2", "Device Specs & Storage", "SoC, RAM, storage bars, battery temp", NovaSubHdr) { onSelect(Screen.SPECS) }
        MenuRow("3", "Network Devices Sweeper", "/24 Sweep, [V] Map, [D] Deep Scan, [W] WoL", NovaSubHdr) { onSelect(Screen.SWEEPER) }
        MenuRow("4", "Network Diagnostics", "Gateway, DNS & HTTPS health audit", NovaSubHdr) { onSelect(Screen.TROUBLESHOOT) }
        MenuRow("5", "Network Bandwidth Test", "Cloudflare 25MB DL / 10MB UL & ping", NovaSubHdr) { onSelect(Screen.SPEED) }
        MenuRow("6", "Live Latency & Throughput", "24-col dual live graph (ICMP / TCP)", NovaSubHdr) { onSelect(Screen.LIVE) }

        SectionTitle("Local AI & Peer Tools", NovaCyan)
        MenuRow("7", "Local AI API & Tok/s Probe", "Ollama, ComfyUI, LM Studio, HALO, vLLM", NovaCyan) { onSelect(Screen.AI_PROBE) }
        MenuRow("8", "LAN Throughput & Jitter", "TCP 52010 peer bench (Win/Linux compat)", NovaCyan) { onSelect(Screen.LAN_BENCH) }
        MenuRow("A", "NovaNET x HALO - AI Sweep", "Scan LAN & Favorites for live AI nodes", NovaCyan) { onSelect(Screen.AI_WATCHDOG) }

        SectionTitle("Advanced & Vault", NovaRedBright)
        MenuRow("B", "Port Sweeper & TCP Listener", "Async port scanner + live TCP listener", NovaRedBright) { onSelect(Screen.PORT_TOOLS) }
        MenuRow("F", "Favorites Vault Manager", "Pin, rename & manage saved LAN targets", NovaGreen) { onSelect(Screen.FAVORITES) }

        NovaCard(title = "Android Sandbox Notes", borderColor = NovaOrange.copy(alpha = 0.45f)) {
            Text(
                text = "Non-root Android restricts OS firewall editing ([B]/[C]), per-process GPU VRAM ([9]), hardware MAC/ARP table reads, and raw AF_PACKET sniffing ([D]). All core LAN, discovery, AI probe, WoL, and TCP 52010 peer tools run natively.",
                color = NovaGrey,
                fontFamily = FontFamily.Monospace,
                fontSize = 10.sp,
                lineHeight = 14.sp
            )
        }
    }
}

@Composable
private fun SectionTitle(title: String, color: Color) {
    Text(
        text = "=== $title ===",
        color = color,
        fontFamily = FontFamily.Monospace,
        fontWeight = FontWeight.Bold,
        fontSize = 12.sp,
        modifier = Modifier.padding(top = 4.dp, start = 2.dp)
    )
}

@Composable
private fun MenuRow(
    key: String,
    title: String,
    subtitle: String,
    keyColor: Color,
    onClick: () -> Unit
) {
    Surface(
        modifier = Modifier.fillMaxWidth().clickable(onClick = onClick),
        shape = RoundedCornerShape(8.dp),
        color = NovaSurfaceHi,
        border = BorderStroke(1.dp, NovaBorder)
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 12.dp, vertical = 10.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = "[$key]",
                color = keyColor,
                fontFamily = FontFamily.Monospace,
                fontWeight = FontWeight.ExtraBold,
                fontSize = 14.sp,
                modifier = Modifier.width(34.dp)
            )
            Column(Modifier.weight(1f)) {
                Text(
                    text = title,
                    color = NovaPurple,
                    fontFamily = FontFamily.Monospace,
                    fontWeight = FontWeight.Bold,
                    fontSize = 13.sp
                )
                Text(
                    text = subtitle,
                    color = NovaGrey,
                    fontFamily = FontFamily.Monospace,
                    fontSize = 10.sp
                )
            }
            Text(
                text = ">",
                color = NovaPink,
                fontFamily = FontFamily.Monospace,
                fontWeight = FontWeight.Bold,
                fontSize = 14.sp
            )
        }
    }
}
