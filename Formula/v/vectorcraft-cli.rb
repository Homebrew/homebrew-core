class VectorcraftCli < Formula
  desc "Headless VectorCraft CLI and MCP server to convert, inspect and script artwork"
  homepage "https://getartcraft.com/apps/vectorcraft"
  url "https://github.com/storytold/vectorcraft/archive/refs/tags/v0.25.1.tar.gz"
  sha256 "9aa0ad83a79c440d9baba103581d648e37c1ffeaf711515eff82794d851b80d8"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/vectorcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5123f865211d3911f429f663f3a42ef26dea76506d8656cc8d885f1cd9c71fbd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bb8550d0f2b2502d94fed2f507e4b5ce47063e8bfc6f2c8b6a9b69ec8d702158"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "74017ad420076bed48a6de86f562b4e0f940eef8ac03fd6f2be6fa36457be4b7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7ff4e7e345d183f9046b37a4dda0a7bc2fb029127d0d42befbffc26910f20534"
    sha256 cellar: :any,                 arm64_linux:       "862066d0ca2c547cd78839904a0228ca98b69118531be204a3242d4196c0d8d5"
    sha256 cellar: :any,                 x86_64_linux:      "ddbe51cca0c1cb6c9bee96dcebf03ad2f84b7e0b54b804617b256a2e3d919ed8"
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
    assert_equal({ "Layer" => 1, "Path" => 1, "Rectangle" => 1 }, info["kinds"])

    system bin/"vectorcraft-cli", "convert", "test.vectorcraft", "test.svg"
    assert_match '<rect x="4" y="4" width="24" height="16"', (testpath/"test.svg").read

    system bin/"vectorcraft-cli", "convert", "test.vectorcraft", "test.png", "--scale", "2"
    png = (testpath/"test.png").binread(24)
    assert_equal "\x89PNG".b, png[0, 4]
    assert_equal [128, 96], png[16, 8].unpack("NN")
  end
end
