class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.3.tar.gz"
  sha256 "eced06289a2e524e845f7256783ced2ffdfc72fe89a807dd5bcfa8833bef30c8"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7b6d20c77dd6d6165d363c33377674640531cc8bde8ef9a58dd91adb7eab35f3"
    sha256               arm64_golden_gate: "2e70c4bb5424892361f166ae70129648db6665e714a6680316773e4bb75d497e"
    sha256               arm64_tahoe:       "dbc8742b81d8d520f338697e2278e416f77dcecba8f53091cf13bbdd04439276"
    sha256               arm64_sequoia:     "9670cf77c2825dc8016c13fd571e793dc171a9f9cf56d026743c7d4bcea7e63a"
    sha256 cellar: :any, arm64_linux:       "4ba29fadd07fc982a6ae39052c4c9fd601f6c3caf679a215ffa6958ffa831860"
    sha256 cellar: :any, x86_64_linux:      "f8c303d80273cbeb9a024ab74ec50aa433c0df33b62ef7d3ffb6c5cdfb817d4b"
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
