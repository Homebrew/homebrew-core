class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.2.tar.gz"
  sha256 "cafce734b074dcf73b18f632a40dacd563b183d3694181f76518f8ffb5b03b05"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "545768e5b3f211cba996f5c1f5e062d43be3a1505b29e831e9c02873f26f1b6c"
    sha256               arm64_golden_gate: "ba9431a7346835c366a069f4393a839b0b64adf23e87a82938971bfa27fb50aa"
    sha256               arm64_tahoe:       "5982aa280cb56b35d21515ac2d9491a361ddc9d291a7881aed89a816adc9f9ee"
    sha256               arm64_sequoia:     "831c4ad73e53c489c9397512f8da3a75093b571934540c14ea17db4ab4f534b4"
    sha256 cellar: :any, arm64_linux:       "0d7c3a74c4d6c84a3d79b404c074a5e31d48abf66a59e83ada1d80f691f3b75a"
    sha256 cellar: :any, x86_64_linux:      "8527a43be0b0de53a994edf08b94507134724beba2ffbba3e61c1a14ee132b65"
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
