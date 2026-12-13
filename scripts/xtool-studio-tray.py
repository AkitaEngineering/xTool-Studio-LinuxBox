#!/usr/bin/env python3
# Copyright (c) 2026 Akita Engineering
# SPDX-License-Identifier: GPL-3.0-only

from hashlib import sha256
from pathlib import Path
import sys

from PyQt6.QtCore import QCoreApplication, QObject, QProcess, QTimer, pyqtClassInfo, pyqtSlot
from PyQt6.QtDBus import QDBus, QDBusConnection, QDBusInterface, QDBusMessage
from PyQt6.QtGui import QIcon
from PyQt6.QtWidgets import QApplication, QMenu, QSystemTrayIcon


INTERFACE = "com.akitaengineering.XToolStudioLinuxBox.Tray"
OBJECT_PATH = "/Tray"
INSTALL_DIR = Path(__file__).resolve().parent
SERVICE = f"{INTERFACE}.i{sha256(bytes(INSTALL_DIR)).hexdigest()}"


@pyqtClassInfo("D-Bus Interface", INTERFACE)
class TrayControl(QObject):
    @pyqtSlot()
    def Quit(self):
        QTimer.singleShot(0, QCoreApplication.quit)


def main(args):
    if args == ["--stop"]:
        app = QCoreApplication(sys.argv)
        bus = QDBusConnection.sessionBus()
        control = QDBusInterface(SERVICE, OBJECT_PATH, INTERFACE, bus)
        control.setTimeout(2000)
        if control.isValid():
            reply = control.call(QDBus.CallMode.Block, "Quit")
            if reply.type() == QDBusMessage.MessageType.ErrorMessage:
                print(reply.errorMessage(), file=sys.stderr)
                return 1
        return 0

    name, program, *arguments = args
    app = QApplication([sys.argv[0]])
    app.setApplicationName(name)
    app.setQuitOnLastWindowClosed(False)

    bus = QDBusConnection.sessionBus()
    if not bus.registerService(SERVICE):
        return 0
    control = TrayControl()
    if not bus.registerObject(OBJECT_PATH, control, QDBusConnection.RegisterOption.ExportAllSlots):
        return 1

    icon = QIcon(str(INSTALL_DIR / "icon.png"))
    if icon.isNull():
        return 1

    def launch():
        QProcess.startDetached(program, arguments)

    menu = QMenu()
    menu.addAction(f"Open {name}", launch)
    menu.addAction("Quit Tray", app.quit)
    tray = QSystemTrayIcon(icon)
    tray.setToolTip(name)
    tray.setContextMenu(menu)

    def activate(reason):
        if reason == QSystemTrayIcon.ActivationReason.Trigger:
            launch()

    tray.activated.connect(activate)
    tray.show()
    return app.exec()


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
