class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.20.tar.gz"
  sha256 "d27e7108c47bc1070b2b67787b6d0bd131619948d1a1abb632e2a66cd668383e"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3103f75743111af59258b312ef9075e4024108f102467cfaf739169e89bd0330"
    sha256               arm64_golden_gate: "8a4077e3b78923c62f085c1ca98121d09829ae7669e1c98b55acd688eebd57c0"
    sha256               arm64_tahoe:       "b3117de14dcca37a149d39d3a91b01655f7a08958242e9c46a19ae10695a8761"
    sha256               arm64_sequoia:     "e20452991923633eb2e00509d35d3b9690d8829ebb6112629a97b740ed635ea6"
    sha256 cellar: :any, arm64_linux:       "86d2de1f51b7aab422fed42fd8300aa1cb78194d7560202ce95799de51783d8b"
    sha256 cellar: :any, x86_64_linux:      "78f7e8bea329e23a7084e93258d50ce17b8a343057115db126f169a78c24e4c3"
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
