package dev.bestgsi.launcher.ui.home

import androidx.compose.runtime.Composable
import androidx.compose.ui.res.stringResource
import dev.bestgsi.launcher.R
import dev.bestgsi.launcher.linux.AppRemoval
import dev.bestgsi.launcher.linux.LinuxApp
import dev.bestgsi.launcher.ui.ConfirmDialog

@Composable
internal fun UninstallLinuxDialog(
    app: LinuxApp,
    removal: AppRemoval,
    onDismiss: () -> Unit,
    onConfirm: () -> Unit,
) {
    val entryOnly = removal is AppRemoval.Entry
    ConfirmDialog(
        stringResource(if (entryOnly) R.string.store_remove_confirm else R.string.store_uninstall_confirm, app.name),
        when (removal) {
            is AppRemoval.Package -> stringResource(R.string.linux_app_removes_package, removal.name)
            is AppRemoval.Program -> stringResource(R.string.linux_app_deletes_file, removal.guestPath)
            is AppRemoval.Entry -> stringResource(R.string.linux_app_deletes_file, "~/.local/share/applications/${removal.file.name}")
        },
        stringResource(if (entryOnly) R.string.store_remove else R.string.store_uninstall),
        onDismiss,
        onConfirm = onConfirm,
    )
}
