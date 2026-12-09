package dev.supernova.novanet.ui.components

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import dev.supernova.novanet.data.FavoriteEntry
import dev.supernova.novanet.net.DeviceKind
import dev.supernova.novanet.net.DiscoveredHost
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

@Composable
fun NovaScreenHeader(
    tag: String,
    title: String,
    isAdvanced: Boolean = false,
    onBack: () -> Unit
) {
    val accent = if (isAdvanced) NovaRedDark else NovaHeader
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(NovaSurface)
            .border(1.dp, if (isAdvanced) NovaRedDark.copy(alpha = 0.6f) else NovaBorder)
            .padding(horizontal = 12.dp, vertical = 10.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = "[<]",
            color = NovaPink,
            fontFamily = FontFamily.Monospace,
            fontWeight = FontWeight.Bold,
            fontSize = 14.sp,
            modifier = Modifier
                .clip(RoundedCornerShape(4.dp))
                .clickable(onClick = onBack)
                .padding(horizontal = 6.dp, vertical = 4.dp)
        )
        Spacer(Modifier.width(8.dp))
        Text(
            text = "[$tag]",
            color = if (isAdvanced) NovaRedBright else NovaSubHdr,
            fontFamily = FontFamily.Monospace,
            fontWeight = FontWeight.Bold,
            fontSize = 14.sp
        )
        Spacer(Modifier.width(8.dp))
        Text(
            text = title,
            color = accent,
            fontFamily = FontFamily.Monospace,
            fontWeight = FontWeight.Bold,
            fontSize = 14.sp,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis
        )
    }
}

@Composable
fun NovaCard(
    modifier: Modifier = Modifier,
    title: String? = null,
    borderColor: Color = NovaBorder,
    content: @Composable ColumnScope.() -> Unit
) {
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(8.dp),
        color = NovaSurface,
        border = BorderStroke(1.dp, borderColor)
    ) {
        Column(modifier = Modifier.padding(12.dp)) {
            if (!title.isNullOrBlank()) {
                Text(
                    text = "--- $title ---",
                    color = NovaSubHdr,
                    fontFamily = FontFamily.Monospace,
                    fontWeight = FontWeight.Bold,
                    fontSize = 12.sp
                )
                Spacer(Modifier.height(8.dp))
            }
            content()
        }
    }
}

@Composable
fun NovaKeyValue(
    key: String,
    value: String,
    valueColor: Color = NovaCyan
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 2.dp),
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Text(
            text = key,
            color = NovaPurple,
            fontFamily = FontFamily.Monospace,
            fontSize = 12.sp,
            modifier = Modifier.weight(0.44f)
        )
        Text(
            text = value,
            color = valueColor,
            fontFamily = FontFamily.Monospace,
            fontWeight = FontWeight.SemiBold,
            fontSize = 12.sp,
            modifier = Modifier.weight(0.56f)
        )
    }
}

@Composable
fun NovaProgressBar(
    progress: Float,
    label: String? = null
) {
    val pct = (progress.coerceIn(0f, 1f) * 100).toInt()
    val barColor = when {
        pct <= 33 -> NovaRedBright
        pct <= 90 -> NovaOrange
        else -> NovaGreen
    }
    Column(modifier = Modifier.fillMaxWidth()) {
        if (!label.isNullOrBlank()) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Text(
                    text = label,
                    color = NovaPurple,
                    fontFamily = FontFamily.Monospace,
                    fontSize = 11.sp,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.weight(1f)
                )
                Spacer(Modifier.width(8.dp))
                Text(
                    text = "[$pct%]",
                    color = barColor,
                    fontFamily = FontFamily.Monospace,
                    fontWeight = FontWeight.Bold,
                    fontSize = 11.sp
                )
            }
            Spacer(Modifier.height(4.dp))
        }
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(8.dp)
                .clip(RoundedCornerShape(4.dp))
                .background(NovaSurfaceHi)
                .border(1.dp, NovaBorder, RoundedCornerShape(4.dp))
        ) {
            Box(
                modifier = Modifier
                    .fillMaxWidth(progress.coerceIn(0f, 1f))
                    .height(8.dp)
                    .background(barColor)
            )
        }
    }
}

@Composable
fun NovaButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    color: Color = NovaPink,
    enabled: Boolean = true
) {
    Button(
        onClick = onClick,
        enabled = enabled,
        modifier = modifier,
        shape = RoundedCornerShape(6.dp),
        contentPadding = PaddingValues(horizontal = 12.dp, vertical = 8.dp),
        colors = ButtonDefaults.buttonColors(
            containerColor = color.copy(alpha = 0.22f),
            contentColor = color,
            disabledContainerColor = NovaSurfaceHi,
            disabledContentColor = NovaGrey
        ),
        border = BorderStroke(1.dp, if (enabled) color else NovaBorder)
    ) {
        Text(
            text = text,
            fontFamily = FontFamily.Monospace,
            fontWeight = FontWeight.Bold,
            fontSize = 12.sp,
            maxLines = 1
        )
    }
}

@Composable
fun NovaOutlineButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    color: Color = NovaSubHdr,
    enabled: Boolean = true
) {
    OutlinedButton(
        onClick = onClick,
        enabled = enabled,
        modifier = modifier,
        shape = RoundedCornerShape(6.dp),
        contentPadding = PaddingValues(horizontal = 10.dp, vertical = 6.dp),
        border = BorderStroke(1.dp, if (enabled) color.copy(alpha = 0.7f) else NovaBorder),
        colors = ButtonDefaults.outlinedButtonColors(contentColor = color)
    ) {
        Text(
            text = text,
            fontFamily = FontFamily.Monospace,
            fontWeight = FontWeight.SemiBold,
            fontSize = 11.sp,
            maxLines = 1
        )
    }
}

@Composable
fun NovaTextField(
    value: String,
    onValueChange: (String) -> Unit,
    label: String,
    modifier: Modifier = Modifier,
    placeholder: String = ""
) {
    OutlinedTextField(
        value = value,
        onValueChange = onValueChange,
        singleLine = true,
        label = { Text(label, fontFamily = FontFamily.Monospace, fontSize = 11.sp, color = NovaSubHdr) },
        placeholder = if (placeholder.isNotEmpty()) {
            { Text(placeholder, fontFamily = FontFamily.Monospace, fontSize = 12.sp, color = NovaGrey) }
        } else null,
        modifier = modifier.fillMaxWidth(),
        colors = OutlinedTextFieldDefaults.colors(
            focusedBorderColor = NovaPink,
            unfocusedBorderColor = NovaBorder,
            focusedTextColor = NovaCyan,
            unfocusedTextColor = NovaText,
            cursorColor = NovaPink,
            focusedContainerColor = NovaBg,
            unfocusedContainerColor = NovaBg
        )
    )
}

@Composable
fun TargetFavoritesBar(
    favorites: List<FavoriteEntry>,
    onSelect: (String) -> Unit
) {
    if (favorites.isEmpty()) return
    Column(modifier = Modifier.fillMaxWidth()) {
        Text(
            text = "Saved Favorites & Recents (tap to fill):",
            color = NovaGrey,
            fontFamily = FontFamily.Monospace,
            fontSize = 10.sp
        )
        Spacer(Modifier.height(4.dp))
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .horizontalScroll(rememberScrollState()),
            horizontalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            favorites.forEach { fav ->
                val badgeColor = if (fav.pinned) NovaGreen else NovaSubHdr
                Surface(
                    shape = RoundedCornerShape(6.dp),
                    color = NovaSurfaceHi,
                    border = BorderStroke(1.dp, badgeColor.copy(alpha = 0.5f)),
                    modifier = Modifier.clickable { onSelect(fav.ip) }
                ) {
                    Row(
                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 5.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        if (fav.pinned) {
                            Text("[PIN] ", color = NovaYellow, fontFamily = FontFamily.Monospace, fontSize = 10.sp, fontWeight = FontWeight.Bold)
                        }
                        Text(fav.label, color = badgeColor, fontFamily = FontFamily.Monospace, fontSize = 11.sp, fontWeight = FontWeight.Bold)
                        Text(" (${fav.ip})", color = NovaCyan, fontFamily = FontFamily.Monospace, fontSize = 10.sp)
                    }
                }
            }
        }
    }
}

fun delayColor(ms: Double): Color = when {
    ms < 0 || ms >= 100.0 -> NovaRedBright
    ms >= 75.0 -> NovaOrange
    ms >= 50.0 -> NovaYellow
    else -> NovaGreen
}

fun asciiIconFor(kind: DeviceKind): List<String> = when (kind) {
    DeviceKind.ROUTER -> listOf(" .--[)))--. ", " | [====] | ", " '--o--o--' ")
    DeviceKind.PC     -> listOf(" .--------. ", " | [::::] | ", " '---||---' ")
    DeviceKind.LAPTOP -> listOf("  .------.  ", "  |      |  ", " /________\\ ")
    DeviceKind.PHONE  -> listOf("   .----.   ", "   |    |   ", "   '-()--'  ")
    DeviceKind.SERVER -> listOf(" .-[====]-. ", " | [AI::] | ", " '-[====]-' ")
    DeviceKind.UNKNOWN-> listOf("   .----.   ", "   | ?? |   ", "   '----'   ")
}

fun colorForKind(kind: DeviceKind): Color = when (kind) {
    DeviceKind.ROUTER  -> NovaCyan
    DeviceKind.PC      -> NovaGreen
    DeviceKind.LAPTOP  -> NovaSubHdr
    DeviceKind.PHONE   -> NovaPink
    DeviceKind.SERVER  -> NovaYellow
    DeviceKind.UNKNOWN -> NovaOrange
}

@Composable
fun DeviceTopologyCard(
    host: DiscoveredHost,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val accent = colorForKind(host.kind)
    val icon = asciiIconFor(host.kind)
    Surface(
        modifier = modifier.clickable(onClick = onClick),
        shape = RoundedCornerShape(8.dp),
        color = NovaSurfaceHi,
        border = BorderStroke(1.dp, accent.copy(alpha = 0.7f))
    ) {
        Column(
            modifier = Modifier.padding(8.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Text(
                text = "[${host.id}] ${host.kind.name}",
                color = accent,
                fontFamily = FontFamily.Monospace,
                fontWeight = FontWeight.Bold,
                fontSize = 10.sp
            )
            Spacer(Modifier.height(4.dp))
            icon.forEach { line ->
                Text(
                    text = line,
                    color = accent,
                    fontFamily = FontFamily.Monospace,
                    fontSize = 11.sp,
                    lineHeight = 12.sp
                )
            }
            Spacer(Modifier.height(4.dp))
            Text(
                text = host.hostname,
                color = NovaText,
                fontFamily = FontFamily.Monospace,
                fontWeight = FontWeight.Bold,
                fontSize = 11.sp,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
            Text(
                text = host.ip,
                color = NovaCyan,
                fontFamily = FontFamily.Monospace,
                fontSize = 10.sp
            )
        }
    }
}
