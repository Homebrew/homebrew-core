class Mitos < Formula
  desc "Fast and minimal text editor"
  homepage "https://mitos.computer"
  url "https://github.com/mitos-editor/mitos/releases/download/v0.4.0/mitos-v0.4.0-source.tar.xz"
  sha256 "8a9526d5241fb2d377027a3def7968bfbdfc1b301f24f3e418335067ac9bfdfd"
  license "MPL-2.0"
  head "https://github.com/mitos-editor/mitos.git", branch: "main"

  # Upstream tags nightly builds; the regex matches only stable version tags.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9703e96dbefde24b7af863db0cd84df82759598a60de8fcb3bad49cd83a14ba7"
    sha256 cellar: :any, arm64_golden_gate: "4953abba7921c14977077bf7bc051d08be924526332dc30b2125095681e35807"
    sha256 cellar: :any, arm64_tahoe:       "9ac9f5c9c53fc65a7d704ff535a478b1a6558914b972d01f4b1e28d7e333a7cf"
    sha256 cellar: :any, arm64_sequoia:     "bb295d7b0ea490dd09211cc298b2abdcce13ce9ec817894cd014cb3dcea07ca4"
    sha256 cellar: :any, arm64_linux:       "5e255826e0da12d8ec5395d01e791ab36c7bce743e2086e763c839b3cbe797f1"
    sha256 cellar: :any, x86_64_linux:      "5e4842fefd55037c1b2214db18380a278bf676ebb5a7777e7bfa26b5463a6140"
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
