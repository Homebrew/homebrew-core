class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2027.1.0.tar.gz"
  sha256 "9173bfc09b0cf38a551aea4bbc00ba576fb47fdf62f0b50d0db95a818c81e6db"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ee9f7128902caba4830bc55fedc75be785dec7d81a7bc6b9609ea2a109f76b9c"
    sha256               arm64_golden_gate: "dc1bf6646793bc3a6e8acffad42a16b7d4683c351dcdf375ecab831af50c43bb"
    sha256               arm64_tahoe:       "5566ca16ed9e87d768e7a7e25aab41f4a703315b6a83dd207e88a250eff699cb"
    sha256               arm64_sequoia:     "ee7487717fe22e0240030f947f81f3b4a03287dd1618930720167b346b86cc4e"
    sha256 cellar: :any, arm64_linux:       "bc0df5c057f43540b368f7cf4c90f171c468248214f90a8768609291a128e351"
    sha256 cellar: :any, x86_64_linux:      "c91f749ec5cd5448ef5b213a75d2249ee19a765c6572e28432761b0432a5d5fa"
  end

  depends_on "cmake" => :build
  depends_on "llvm" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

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
