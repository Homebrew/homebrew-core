class Mitos < Formula
  desc "Fast and minimal text editor"
  homepage "https://mitos.computer"
  url "https://github.com/mitos-editor/mitos/releases/download/v0.2.1/mitos-v0.2.1-source.tar.xz"
  sha256 "c8723ee283415ed6de8d6daf8cc0086a5d15582b1b16b9499e8c63e653988bc8"
  license "MPL-2.0"
  head "https://github.com/mitos-editor/mitos.git", branch: "main"

  # Upstream tags nightly builds; the regex matches only stable version tags.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "112e323c60ee4ce11b2481e437a6eedbce89f3e977934567091443655b7dab83"
    sha256 cellar: :any, arm64_golden_gate: "3402adea5362dd2f7ebd78394b54e5eb541055387fbcea005d33b60f5ad1aad7"
    sha256 cellar: :any, arm64_tahoe:       "b021481b5a1362a63f7f6fb4988486ad805c8368b69f9902d19f368f83747be2"
    sha256 cellar: :any, arm64_sequoia:     "d0166f8b1ff770f3c7ccd7f51b21df5fcfa1bc5388fb1e5dbf9aff79020c8e97"
    sha256 cellar: :any, arm64_linux:       "b3b548c60cdccadf57b7c597ffc9f8d3ddfe5dc5e94049a3fcb0e93f59ef559b"
    sha256 cellar: :any, x86_64_linux:      "972fda41dc6fcd95d4f8109341f28eeafaf8fc68e188bca7fbc36253a6499da3"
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
    assert_match(/Tree-sitter parser:.*✓/, health)
    assert_match(/Highlight queries:.*✓/, health)
  end
end
