class Feterm < Formula
  desc "GPU-rendered terminal with Cisco, Arista and Juniper syntax highlighting"
  homepage "https://faheeme.gitlab.io/feterm-site/"
  url "https://gitlab.com/faheeme/feterm/-/archive/v0.7.2/feterm-v0.7.2.tar.gz"
  sha256 "d4ebe8b982663b1f8da0f68d0a0c8c7dcfed81f37787d60006795da5c100990e"
  license "MIT"
  head "https://gitlab.com/faheeme/feterm.git", branch: "main"

  bottle do
    root_url "https://github.com/faheeme/homebrew-tap/releases/download/feterm-0.7.1"
    sha256 arm64_tahoe:   "c121af4abb69757eafdca1a0800add922fb9b5eae3af8eb763ba6480b0a2b916"
    sha256 arm64_sequoia: "a9cdae5c99f21d7e2f7c3f50a7cf1ec3bf70ea75f02e53905e1f4ee40f0726b3"
  end

  depends_on "pkgconf" => :build
  depends_on "fontconfig"
  depends_on "freetype"
  # Linux users: FEterm has COPR (Fedora/RHEL) and PPA (Ubuntu) packages.
  depends_on :macos
  depends_on "pcre2"
  depends_on "sdl3"

  # C23 (<stdckdint.h>, nullptr) needs Apple clang 17 (Xcode 16.3) or newer.
  on_macos do
    depends_on "llvm" => :build if DevelopmentTools.clang_build_version < 1700
  end

  def install
    ENV.llvm_clang if DevelopmentTools.clang_build_version < 1700

    # Data is looked up through the stable opt path, so it survives upgrades.
    args = %W[PREFIX=#{prefix} WERROR=]
    system "make", *args, "DATADIR=#{opt_pkgshare}"
    system "make", *args, "DATADIR=#{pkgshare}", "install"
    system "make", *args, "DATADIR=#{opt_pkgshare}", "app-unbundled"
  end

  def caveats
    s = <<~EOS
      To launch FEterm from Launchpad, the Dock or Spotlight:
        ln -sf #{opt_prefix}/FEterm.app /Applications/FEterm.app
    EOS
    if Hardware::CPU.intel?
      s += <<~EOS

        Homebrew no longer provides ready-built packages for Intel Macs, so this
        install and every upgrade compile FEterm's libraries from source. The
        Intel disk image installs in seconds instead:
          https://faheeme.gitlab.io/feterm-site/download.html
      EOS
    end
    s
  end

  test do
    assert_match "FEterm #{version}", shell_output("#{bin}/feterm --version")
    assert_path_exists pkgshare/"fonts.conf"
    assert_path_exists prefix/"FEterm.app/Contents/MacOS/feterm"
  end
end
