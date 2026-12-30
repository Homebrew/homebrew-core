class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.22.tar.gz"
  sha256 "db5dc32963eb48505682770ebf8d2acaa1d098a9312d31ac9f34d49b384bbd51"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d198745013fbe74028bdc637f6a5b7e60a4da2da85cbdf95c7ff05455dfb79da"
    sha256               arm64_golden_gate: "7acc309c5ba2bce1bd3dcbe515fbb33629c70ee9c22d8908e05d5997d54d833c"
    sha256               arm64_tahoe:       "f14cbac52b2e525a5f8e807257d54a120bf5ac22c6a1dd798b4127189c1be012"
    sha256               arm64_sequoia:     "3f3ebd0632d219a8a4c86da90c1d5d774b67db5fc6fca6e1fa643ff7047ec57d"
    sha256 cellar: :any, arm64_linux:       "848682a0b921fae4f9c6aa071b3b2283fb356c4c4b9337ceb2444a948ae8d8af"
    sha256 cellar: :any, x86_64_linux:      "01e07d973076afc5a86589be033d59d45aa2e154b824994895d329c0341cb1ef"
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
