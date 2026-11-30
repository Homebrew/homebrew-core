class VectorcraftCli < Formula
  desc "Headless VectorCraft CLI and MCP server to convert, inspect and script artwork"
  homepage "https://getartcraft.com/apps/vectorcraft"
  url "https://github.com/storytold/vectorcraft/archive/refs/tags/v0.25.0.tar.gz"
  sha256 "5fd6226991b259eaae72700d528099ea89ed6639415e23199dd773b23ac98427"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/vectorcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2eb03edbb0cbc6e172c36e43437e750e9821ee61ef1b94982fb026c3bc5a63dd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cd478953ebc789fb790131ed1e1827015de0a433a9863041dc7a38e017f484d8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f851b6fe30ab2e18c59148b5fdca0a455bdcc0801d0ae3c875e72142a58751b0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d65f48b0117f860e58401ee1a0f578d1e3dee6274881dab4a5abac23d80db561"
    sha256 cellar: :any,                 arm64_linux:       "17b15eaab9eba3dcb41e054d37dc54f46fd9f21ca81f2183015e36f74203d10b"
    sha256 cellar: :any,                 x86_64_linux:      "e270d4c790da289ccf3e6bcdbd629ce2c4df19a7ab26a26dfe19852f119918f1"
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
