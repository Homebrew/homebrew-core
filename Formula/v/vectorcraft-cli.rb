class VectorcraftCli < Formula
  desc "Headless VectorCraft CLI and MCP server to convert, inspect and script artwork"
  homepage "https://getartcraft.com/apps/vectorcraft"
  url "https://github.com/storytold/vectorcraft/archive/refs/tags/v0.27.0.tar.gz"
  sha256 "228c923d52bf82a526ccecd02c706d11de34ce5bb486aaf9de986622301b7fce"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/vectorcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0a416a91a2de1b788997847d05756a49a238dca90f431ab020916d9eba108d21"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "342e9bc1ae65243cfc6bc36528aa64560717668b41dec1a1c2065d5aad18a1a2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a44abcf115e65deb1ad75ccc0c90013155d02fc9929b372fc07a71a67e6e3d6d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "84d77ccad7883238d99af5b84a923021a862a8afd9cf0919407b368ae8b640cc"
    sha256 cellar: :any,                 arm64_linux:       "6a6e6341beeea5723e33926199cef24ead61ec78f6b2ecd276a34d0afb80e0d6"
    sha256 cellar: :any,                 x86_64_linux:      "016983e58108924ea6a1649df98e7640b12870dd2080117b32b325498003ab9d"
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
