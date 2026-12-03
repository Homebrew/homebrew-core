class VectorcraftCli < Formula
  desc "Headless VectorCraft CLI and MCP server to convert, inspect and script artwork"
  homepage "https://getartcraft.com/apps/vectorcraft"
  url "https://github.com/storytold/vectorcraft/archive/refs/tags/v0.25.2.tar.gz"
  sha256 "058613ea676a1c231dff060f94641caaf0d042fc6e176124f141e55da07abe72"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/vectorcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "8572455ce304e53b48c72b2e4eea9463e96707391718c7a30fdf3e1cbc89f605"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8323b370378d21715dfd20ee9b69dfadba260cff6cd7f7f869e23875270c49ce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ca379b534c84a4488e67abd0424411dc5f302a68ada9d3cd4c5a0dbca24bc6ce"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e2184fd8ed105ce4688f7e69f64e400af05070911f2be45a66ff1e54185e31e4"
    sha256 cellar: :any,                 arm64_linux:       "ee59453aae8c165697fe50280d04559261dc8a7f49b8c94c090a9e0f805e9939"
    sha256 cellar: :any,                 x86_64_linux:      "f2ee8f0e5fe023cf32e8812edfa6586ca1c494e50ce9d6aff5f1adbfbb76f9f3"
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
