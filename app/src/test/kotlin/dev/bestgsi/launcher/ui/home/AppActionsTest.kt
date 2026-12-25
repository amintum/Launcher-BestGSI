package dev.bestgsi.launcher.ui.home

import dev.bestgsi.launcher.linux.AppRemoval
import dev.bestgsi.launcher.linux.LinuxApp
import dev.bestgsi.launcher.widgets.WidgetSpec
import dev.bestgsi.launcher.widgets.lang.OwlKind
import org.junit.Assert.assertEquals
import org.junit.Test
import java.io.File

class AppActionsTest {
    private val spec = WidgetSpec(File("/data/widgets/notes.owl"), "notes", 0, 0, null, kind = OwlKind.App)
    private val hit = AppHit.Owl(spec)

    private fun handlers(
        edited: MutableList<String>,
        pinned: MutableList<String> = mutableListOf(),
        uninstalled: MutableList<String> = mutableListOf(),
    ) = AppHandlers(
        launch = {},
        pin = { pinned += it.key },
        info = {},
        uninstall = {},
        uninstallLinux = { app, _ -> uninstalled += app.id },
        remove = {},
        shortcuts = { error("no shortcuts") },
        edit = { edited += it.name },
        share = {},
        removeOwl = {},
    )

    @Test fun owlActionsDoNotOfferVoice() {
        assertEquals(listOf("pin", "edit", "share", "remove"), hit.actionWords())
    }

    @Test fun editOpensTheFile() {
        val edited = mutableListOf<String>()
        hit.act("edit", handlers(edited))
        assertEquals(listOf("notes"), edited)
    }

    @Test fun theAppStoreIsOnlyPinned() {
        val store = AppHit.Store("app store")
        val pinned = mutableListOf<String>()
        assertEquals(listOf("pin"), store.actionWords())
        for (word in listOf("pin", "remove", "edit")) store.act(word, handlers(mutableListOf(), pinned))
        assertEquals(listOf("launcher:store"), pinned)
    }

    @Test fun aLinuxAppIsUninstalledOnlyWhenSomethingCanBeRemoved() {
        val app = LinuxApp("btop", "btop", true, "btop", null)
        val uninstalled = mutableListOf<String>()
        val handlers = handlers(mutableListOf(), uninstalled = uninstalled)
        assertEquals(listOf("pin"), AppHit.Linux(app).actionWords())
        AppHit.Linux(app).act("uninstall", handlers)
        assertEquals(emptyList<String>(), uninstalled)
        val packaged = AppHit.Linux(app, AppRemoval.Package("btop"))
        assertEquals(listOf("pin", "uninstall"), packaged.actionWords())
        packaged.act("uninstall", handlers)
        assertEquals(listOf("btop"), uninstalled)
        val entry = AppHit.Linux(app, AppRemoval.Entry(File("btop.desktop")))
        assertEquals(listOf("pin", "remove"), entry.actionWords())
        entry.act("remove", handlers)
        assertEquals(listOf("btop", "btop"), uninstalled)
    }
}
