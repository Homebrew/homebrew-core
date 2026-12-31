class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.23.tar.gz"
  sha256 "d9ba1c97031d1b2683a898c931d406e040dfebb465ed4c6254d384dcfb769611"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "58ac34f1f91e3ea9a9df71a1e4d756c2b8582c1007afacc780a8ec46a9339b93"
    sha256               arm64_golden_gate: "39cdd9a0025ced01c182bdc2ef63728170b0aa13c89f21f74eeb4d6999aaf600"
    sha256               arm64_tahoe:       "1fd086646a4a08e9c5ccd0e127cc58c850ae047d05433e3edcf14119e3c38d8e"
    sha256               arm64_sequoia:     "17ee099b49b52be5190e331279fd581d1600fdbc45315ede4473edb4732da1bf"
    sha256 cellar: :any, arm64_linux:       "6d462ca932594a10afbaf96ce5425e6d0fb461b10102c29300439c5600bef503"
    sha256 cellar: :any, x86_64_linux:      "3d83d15f45f27a034118e52c981d7a5c4f7ae7120ec93ad4f4b76f26050f976d"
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
