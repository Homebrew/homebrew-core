class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.5.tar.gz"
  sha256 "366ec328d2563f50db3d9eb894319bef5b3fd07d4723539db4d468c7a0be052a"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4d69af42ea7e9c40332d57ed8ebbeb9e617e7bd46e77d9822d913e79ac49302d"
    sha256               arm64_golden_gate: "bc774eb53250e249f20b6beed4458329bbacd1ab068e2f501f01b9b66b37d228"
    sha256               arm64_tahoe:       "8b42de3bde68f5a1427c8599210c53fab4b015a37a0412e674f0954813cc27d3"
    sha256               arm64_sequoia:     "83f687ff08b8c757c206099641ecbd37175695450d1d80da1d7bce4646dfadfb"
    sha256 cellar: :any, arm64_linux:       "a3c88464f3921da792dfe8e138ebdfccd4c91a77aff5868077e3103b99f5bd30"
    sha256 cellar: :any, x86_64_linux:      "053a472471ff64ac8d912ca6869a3c0a5a850a58706977001b396435a210f269"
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
