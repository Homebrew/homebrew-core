class Mitos < Formula
  desc "Fast and minimal text editor"
  homepage "https://mitos.computer"
  url "https://github.com/mitos-editor/mitos/releases/download/v0.3.0/mitos-v0.3.0-source.tar.xz"
  sha256 "7f9d5fc64bc3a1ed7843353ea930dd6b1032485b4f75d6f10304963107e7d1be"
  license "MPL-2.0"
  head "https://github.com/mitos-editor/mitos.git", branch: "main"

  # Upstream tags nightly builds; the regex matches only stable version tags.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9c2888be282680ef4f2b4418c5074a5815488d40662c13a87f8bc44a534e2f2e"
    sha256 cellar: :any, arm64_golden_gate: "d80d6ef20b760ab31e4fabbd224279db1a4775219f29416f24b4306ea73eebe9"
    sha256 cellar: :any, arm64_tahoe:       "ff818352289ed7e1b790424e2dd19feeb9aca6237ce328ce51c6d0ba4d439928"
    sha256 cellar: :any, arm64_sequoia:     "c062440a31a38567273a945916a77a9c96138ec7491ad9970c039ed6fb672911"
    sha256 cellar: :any, arm64_linux:       "cc08c32a0c3829dbb9446c38f50426c12d9c2c530a5a1a0c3b7934b80983e623"
    sha256 cellar: :any, x86_64_linux:      "45cc44ee2c89af11edcd2dae2a4224d32ad6f7cec6b39ae76069f7ccd24de884"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args

    # Release archives already contain the pinned grammar sources.
    system "cargo", "run", "--locked", "--package", "grammar-build", "--bin", "grammar-fetch" if build.head?
  end

  def install
    # Write compiled grammars into the build tree's runtime directory.
    ENV["CARGO_MANIFEST_DIR"] = buildpath/"crates/term"

    system "cargo", "install", "-vv", *std_cargo_args(path: "crates/term")
    system bin/"ms", "--grammar", "build", "--strict"

    rm_r "runtime/grammars/sources/"
    libexec.install "runtime"
    bin.env_script_all_files libexec/"bin", MITOS_RUNTIME: "${MITOS_RUNTIME:-#{libexec}/runtime}"

    bash_completion.install "contrib/completion/ms.bash" => "ms"
    fish_completion.install "contrib/completion/ms.fish"
    zsh_completion.install "contrib/completion/ms.zsh" => "_ms"
  end

  test do
    assert_match "Mitos terminal application", shell_output("#{bin}/ms --help")

    health = shell_output("#{bin}/ms --health rust")
    assert_match(/parser.*loaded/, health)
    assert_match(/Highlight.*queries.*found/, health)
  end
end
