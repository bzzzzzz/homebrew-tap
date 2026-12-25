cask "grove" do
  version "0.2.0"
  sha256 "e7d33b638f4f4162bee38de78e90b06d0381cbe71e896cc0849b962851df7c42"

  url "https://github.com/bzzzzzz/grove/releases/download/v#{version}/Grove.app-aarch64-apple-darwin.zip"
  name "Grove"
  desc "Files as a typed graph that you and your agents can read, search and write"
  homepage "https://github.com/bzzzzzz/grove"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Grove.app"
  # Not `upheap`, which the cask of that name links: two casks can't link one name.
  binary "#{appdir}/Grove.app/Contents/Helpers/grove"

  # The app isn't notarized, so Gatekeeper would refuse to open it while it carries the quarantine flag Homebrew sets
  # on downloads.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Grove.app"]
  end

  # Runs on an upgrade too, so it leaves the service on, and only `zap` removes that.
  uninstall quit: "org.typed-graph.grove"

  zap launchctl: "grove.serve",
      trash:     [
        "~/Library/Logs/grove.log",
        "~/Library/Preferences/org.typed-graph.grove.plist",
      ]

  caveats <<~EOS
    Upheap's command line, upheap, is in Grove.app but isn't linked. To link it, open Grove and choose
    Settings > Install the grove command.
  EOS
end
