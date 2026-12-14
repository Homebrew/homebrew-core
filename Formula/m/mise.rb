class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.8.tar.gz"
  sha256 "1e644fbd109c653dfceaaac0a741475086e2a5147667a76af6da74e598785897"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "42d7300ed8537273e7508d05b55aae37192520b06335988eb144d1857c5475a1"
    sha256               arm64_golden_gate: "f40b59213e29cae4ac2c16fe270a435fb2ec4479d57e237377a830db7298fe5e"
    sha256               arm64_tahoe:       "d73f35f3c3b591b62414def7853bc6b9d0ac8a272986ff8f82ba62950787d0d7"
    sha256               arm64_sequoia:     "4ad577b5ed840a835d7ba8ef4cad7b7ad4c9bea630155e38c2434b8177eb2119"
    sha256 cellar: :any, arm64_linux:       "b94ce2001fbc7b46fa4b97a68081c62a0402133cbb777443f2af22cae7824181"
    sha256 cellar: :any, x86_64_linux:      "ab87cc868cf0b9f2b7d76d3cce72fab35c4ac2804e1d1bd08d005b9d0596b900"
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
