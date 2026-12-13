class EffectcraftCli < Formula
  desc "Headless EffectCraft motion graphics renderer and scripting tool, with MCP"
  homepage "https://getartcraft.com/apps/effectcraft"
  url "https://github.com/storytold/effectcraft/archive/refs/tags/v0.26.0.tar.gz"
  sha256 "c63bc708a0190b54ac14d059d80e24530eb6e60367274380738322a0d5954ec7"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/storytold/effectcraft.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2c5915548d210326adb896f0a576cdd2b8447fbfe5470bc94bdba493b1bfbbeb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c601c16c5212ac202e3b6e160453de1a88d513fb7eacbc609541a6c2680a4325"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4b44a102a4e07cc5154a9a492c3555f6648e340fb329e80de738d2f9dc9d7da8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cbd268d24805dffc26129ead77919b49e843072de70f8d34b153660fe5a82426"
    sha256 cellar: :any,                 arm64_linux:       "0ab625e7f1a8d3274b8e68e43a7eea051f2e16b5704b08267a8d07e998d518fe"
    sha256 cellar: :any,                 x86_64_linux:      "074923c60cdc4406e14cdd3a1d445b3278f6b7f956ed92c23b386f2f07c72674"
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
