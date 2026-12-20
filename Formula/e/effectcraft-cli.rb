class EffectcraftCli < Formula
  desc "Headless EffectCraft motion graphics renderer and scripting tool, with MCP"
  homepage "https://getartcraft.com/apps/effectcraft"
  url "https://github.com/storytold/effectcraft/archive/refs/tags/v0.27.0.tar.gz"
  sha256 "38375a46f79e5c4c4da3036c91a98c58640b4cabbbf87f9e026a3e87149e8284"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/effectcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0b32b5211086e36690fd195dfe2cf683f2deb10485d2f8d1ebb9f28600fc4632"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "48a431955e09d9546f3f949a7f4c4ad4c681ef8da723b23e16c6ee274980f250"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "30a2ebf117e4ccd60bd6d430b383ac37314502eb007f3afa66bf6bbb27a7b485"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ed3af091113bbb5dfb6310a08c9a85a38959ffff22ee1d5533b55586bbebbac4"
    sha256 cellar: :any,                 arm64_linux:       "ce32bfe1ead7a2619f9d9c1bcce122cc09ca2b1354323cfd5c61fcc75c68aaf2"
    sha256 cellar: :any,                 x86_64_linux:      "c71780b8f47131184bdd0399fb2dca5e1750a773abca8eead47d3ea5ecc91518"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/effectcraft-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/effectcraft-cli --version")

    params = '{"name":"Main","width":320,"height":180,"duration":3}'
    output = shell_output("#{bin}/effectcraft-cli exec comp.new --params '#{params}' " \
                          "--empty --save-as test.ecproj --json")
    assert_equal "test.ecproj", JSON.parse(output)["saved"]

    solid = '{"color":"#00ff00","name":"Green"}'
    system bin/"effectcraft-cli", "exec", "layer.newSolid", solid, "test.ecproj", "--save", "--json"
    system bin/"effectcraft-cli", "set", "Main", "Green", "transform/opacity", "25", "test.ecproj", "--save", "--json"
    output = shell_output("#{bin}/effectcraft-cli get Main Green transform/opacity test.ecproj --json")
    assert_in_delta 25.0, JSON.parse(output)["value"], 0.001

    output = shell_output("#{bin}/effectcraft-cli render-frame test.ecproj --comp Main --out frame.png --json")
    frame = JSON.parse(output)
    assert_equal [320, 180], [frame["width"], frame["height"]]
    assert_equal "\x89PNG".b, (testpath/"frame.png").binread(4)
  end
end
