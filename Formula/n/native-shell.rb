class NativeShell < Formula
  desc "Native UI framework and toolchain for Rust and TSX apps"
  homepage "https://nsh.dev"
  url "https://github.com/longbridge/nsh/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "1137d0dedfbb41a5b32dadc906e5ce0276a5b3063572e71ecb343135ed3f01bc"
  license "Apache-2.0"
  head "https://github.com/longbridge/nsh.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "llvm" => :build # libclang for bindgen
    depends_on "pkgconf" => :build
    depends_on "cairo"
    depends_on "fontconfig"
    depends_on "glib"
    depends_on "graphene"
    depends_on "gtk4"
    depends_on "harfbuzz"
    depends_on "pango"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # nsh finds its runtimes beside its own executable (`bin/nsh` next to
    # `runtime/<platform>/<binary>`), so the whole layout lives in libexec.
    system "cargo", "install", *std_cargo_args(root: libexec, path: "crates/nsh-cli")

    # The development host runs apps from `nsh run`, and `nsh package` makes
    # app bundles from the release runner. `cargo install` puts them in a
    # `bin/` that nsh does not look in, so they are moved into place.
    built = buildpath/"runtime"
    if OS.mac?
      platform = "macos"
      system "cargo", "install", *std_cargo_args(root: built, path: "crates/nsh-macos-host", features: "nshm")
      system "cargo", "install", *std_cargo_args(root: built, path: "crates/nsh-macos-app")
    else
      # Homebrew has no WebKitGTK 6.0: web views show a placeholder.
      platform = "linux"
      system "cargo", "install", "--no-default-features",
             *std_cargo_args(root: built, path: "crates/nsh-linux-host")
      system "cargo", "install", "--no-default-features",
             *std_cargo_args(root: built, path: "crates/nsh-linux-app",
                             features: %w[js shader editor emoji-picker highlight math plot rich-editor zlib crypto
                                          websocket updater svg net sound webp])
    end
    (libexec/"runtime"/platform).install (built/"bin").children

    bin.install_symlink libexec/"bin/nsh"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nsh --version")
    system bin/"nsh", "init", "hello"
    assert_match "1 passed", shell_output("#{bin}/nsh test hello 2>&1")
    system bin/"nsh", "build", "hello", "-o", testpath/"out", "--release"
    assert_path_exists testpath/"out/bundle.nshc"
  end
end
