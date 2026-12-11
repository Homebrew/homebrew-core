class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.6.tar.gz"
  sha256 "3d575e200bf92340e05de1594d5eadbd902568b9605623069a09bf63834b8a15"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e2c936966ddac2d1637463c5c556b3aa3eb8a2ddbe0a988e28d547a57ab0d1d4"
    sha256               arm64_golden_gate: "e8ea76dc57da1c62b846c14885d18d00770651679503f655babbf36c426dc46f"
    sha256               arm64_tahoe:       "11cd8458e1ec9568502beb306f29126329ce8cfa809c78274afc34add541d212"
    sha256               arm64_sequoia:     "5a355a593127996040dc9f0c30e0fac036d018e31016086e72ac90443b7ca117"
    sha256 cellar: :any, arm64_linux:       "ae334dcf246583d6eedffaf7b870c15b7ffbd1891c81a88251c0c7bf6bdb35b1"
    sha256 cellar: :any, x86_64_linux:      "337525fdf5736a26507f7a4511db6a7d4aa570b9f1f58e7ef94582ae3d706118"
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
