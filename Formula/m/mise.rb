class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.16.tar.gz"
  sha256 "63d295a3e3670b19f9c985054a438808a146bc2d0dbf54b5410b5bad8b0b0482"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "513806f7534dd5b8dcd65a92122920238ce990a159fb8ecb622d049ed8d560e2"
    sha256               arm64_golden_gate: "c04033f82efc1c06dcde6be41985536c92bcfdc8b8af179d59ff8605362eb66b"
    sha256               arm64_tahoe:       "186c64c11465c20a9a9eefb9f8c80cb71cedea7ab9a35621fa9fdbc4e6c30146"
    sha256               arm64_sequoia:     "0d8ee215e58ca5556c3f2b68f78971862bab05d14376a01cf5d80fa33bfd1f8a"
    sha256 cellar: :any, arm64_linux:       "29dd1429cb7f5b7a12d9ba56ac6207bf41f16d43776c54e143886c7d19277fc3"
    sha256 cellar: :any, x86_64_linux:      "5254136fb9cded80d45c10a9f8b747d900f9a101a2da62995e685debb1ef9659"
  end

  depends_on "cmake" => :build
  depends_on "llvm" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "bzip2"

  on_linux do
    depends_on "openssl@4"
  end

  # downloads crates during install and binaries in the test
  deny_network_access! :postinstall

  def install
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?

    system "cargo", "install", *std_cargo_args
    man1.install "man/man1/mise.1"
    lib.mkpath
    touch lib/".disable-self-update"
    (share/"fish/vendor_conf.d/mise-activate.fish").write <<~FISH
      if [ "$MISE_FISH_AUTO_ACTIVATE" != "0" ]
        #{opt_bin}/mise activate fish | source
      end
    FISH

    # Untrusted config path problem, `generate_completions_from_executable` is not usable
    bash_completion.install "completions/mise.bash" => "mise"
    fish_completion.install "completions/mise.fish"
    zsh_completion.install "completions/_mise"
  end

  def caveats
    <<~EOS
      If you are using fish shell, mise will be activated for you automatically.
    EOS
  end

  test do
    system bin/"mise", "settings", "set", "experimental", "true"
    system bin/"mise", "use", "go@1.23"
    assert_match "1.23", shell_output("#{bin}/mise exec -- go version")
  end
end
