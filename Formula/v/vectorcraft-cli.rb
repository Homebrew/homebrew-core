class VectorcraftCli < Formula
  desc "Headless VectorCraft CLI and MCP server to convert, inspect and script artwork"
  homepage "https://getartcraft.com/apps/vectorcraft"
  url "https://github.com/storytold/vectorcraft/archive/refs/tags/v0.26.0.tar.gz"
  sha256 "85d0ed27caa2f364970e78bbda93cde1b755ba275276a298b97d3375bc2b8818"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/vectorcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ef0113709e0b4a1f05a7d596504a0c948f2c22b4cd9db43743fbf6043cfa9bca"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "97eb49c77e699f9eb9a6b144d31de92f1a51d1c2ce249159ccdf1424d38ee55e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "598cf8e5aa21e43cec1dae6f90ec9b453e40b6c70966180d7acd2456b5676429"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a3ec569479262245ae085e4fd286f1648de86db26158019e0b9d3e5dd0af0024"
    sha256 cellar: :any,                 arm64_linux:       "158a9e1d4afbdcdab237ecf88ec8a8565107b8fb7d693115cccaaab6f9457d5f"
    sha256 cellar: :any,                 x86_64_linux:      "75c1d591065fba020ecabecab7d964a905f6ee17ae13b21d6d58882e4b380d34"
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
