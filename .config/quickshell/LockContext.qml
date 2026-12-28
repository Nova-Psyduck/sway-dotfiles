import QtQuick
import Quickshell
import Quickshell.Services.Pam

Scope {
    id: root

    signal unlocked()
    signal failed()

    property string currentText: ""
    property bool authenticating: false
    property string statusMessage: ""
    property bool isError: false
    property bool _pendingSubmit: false

    function reset() {
        currentText = "";
        authenticating = false;
        statusMessage = "";
        isError = false;
        _pendingSubmit = false;
    }

    function submit() {
        if (authenticating || currentText.length === 0)
            return;

        authenticating = true;
        isError = false;
        statusMessage = "Authenticating...";

        if (pam.responseRequired) {
            _pendingSubmit = false;
            pam.respond(currentText);
        } else {
            _pendingSubmit = true;
            if (!pam.active)
                pam.start();
        }
    }

    PamContext {
        id: pam
        config: "swaylock"
        user: Quickshell.env("USER")

        onResponseRequiredChanged: {
            if (responseRequired && root._pendingSubmit && root.currentText.length > 0) {
                root._pendingSubmit = false;
                pam.respond(root.currentText);
            }
        }

        onPamMessage: {
            if (messageIsError) {
                root.statusMessage = message;
                root.isError = true;
            }
        }

        onCompleted: result => {
            root.authenticating = false;
            root._pendingSubmit = false;

            if (result === PamResult.Success) {
                root.reset();
                root.unlocked();
            } else {
                root.currentText = "";
                root.isError = true;
                root.statusMessage = result === PamResult.MaxTries
                    ? "Too many attempts"
                    : "Incorrect password";
                root.failed();
                pam.start();
            }
        }
    }

    function startPam() {
        reset();
        pam.start();
    }

    function stopPam() {
        pam.abort();
        reset();
    }
}
