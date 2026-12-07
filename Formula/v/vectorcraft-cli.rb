class VectorcraftCli < Formula
  desc "Headless VectorCraft CLI and MCP server to convert, inspect and script artwork"
  homepage "https://getartcraft.com/apps/vectorcraft"
  url "https://github.com/storytold/vectorcraft/archive/refs/tags/v0.25.3.tar.gz"
  sha256 "deadcf72ba3dff6a95de5d9b84e5198df0ad9e678b304b0608a8db9cb386d066"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/vectorcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "16c03033a738a01d0f114d7d4bbb6a206c5dc36c9927f236e4fa4474d65956d4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a39e818679cb4cf09269ed2f91b51b7f3d683a482d2e07b7b1bc81c17187bdd8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3b3768709b6e26255145a4095fea85d5c6c4e38682dc8b36bdafa62dbea8d940"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1d7074b2b1c43601b5987b1d5a5852eb55dce31b991dc75c28eaec5c145c47ee"
    sha256 cellar: :any,                 arm64_linux:       "ca88e096fd69bcf0defae1e5bb9fc7d35bdea0109b5ad901b2e78e6332c3f601"
    sha256 cellar: :any,                 x86_64_linux:      "de1a128469cbd50324c077669ccdfeaaa6097dda495b30960e73d441c77207bb"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/vectorcraft-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vectorcraft-cli --version")

    system bin/"vectorcraft-cli", "run", "--cmd", "file.new", "--params", '{"width":64,"height":48,"units":"Pixels"}',
           "--cmd", "shape.rectangle", "--params", '{"x":4,"y":4,"width":24,"height":16}',
           "--cmd", "shape.star", "--params", '{"cx":44,"cy":30,"radius1":12,"radius2":6}',
           "--export", "test.vectorcraft"
    info = JSON.parse(shell_output("#{bin}/vectorcraft-cli info test.vectorcraft"))
    assert_equal [0, 0, 64, 48], info["artboards"].first["rect"]
    assert_equal({ "Layer" => 1, "Rectangle" => 1, "Star" => 1 }, info["kinds"])

    system bin/"vectorcraft-cli", "convert", "test.vectorcraft", "test.svg"
    assert_match '<rect x="4" y="4" width="24" height="16"', (testpath/"test.svg").read

    system bin/"vectorcraft-cli", "convert", "test.vectorcraft", "test.png", "--scale", "2"
    png = (testpath/"test.png").binread(24)
    assert_equal "\x89PNG".b, png[0, 4]
    assert_equal [128, 96], png[16, 8].unpack("NN")
  end
end
