class Picoruby < Formula
  desc "Smallest Ruby implementation for microcontrollers"
  homepage "https://picoruby.org"
  url "https://github.com/picoruby/picoruby.git",
      tag:      "4.1.0",
      revision: "09dbb9d040f47916896aae265a44b62241381e14"
  license "MIT"
  head "https://github.com/picoruby/picoruby.git", branch: "master"

  bottle do
    manifest_sha256 "1913e58d2ff19c5234199a85fc0fb39ba27f36c9d50631a50b2aa6a3c360b16d"
    sha256 cellar: :any, arm64_golden_gate: "1552fcb57b0030a55ef42c911802312654e86e7ab16a5bfff665ed1bc7357d32"
    sha256 cellar: :any, arm64_tahoe:       "81e250825144ae2cb7b7cf9ac6a8f2d53ef090d5a4ba68ece5925bcf68fa82d0"
    sha256 cellar: :any, arm64_sequoia:     "a41d0e4d39103335073574b2eb15487383d4c91441ca706f239f63ae3e473496"
    sha256 cellar: :any, arm64_linux:       "b41d945748814df11c75980824d8e562bf3c24b60683011ea1dbefb5790bf42f"
    sha256 cellar: :any, x86_64_linux:      "46bfca644ce83e985184300e99ff426b42201297ead2ceb5d711203c765e4df3"
  end

  depends_on "ruby" => :build # for numbered block parameter `_1'
  depends_on "openssl@4"

  deny_network_access!

  def install
    ENV["MRUBY_CONFIG"] = buildpath/"build_config/default.rb"
    system "rake"
    bin.install Dir["build/host/bin/*"]
    lib.install Dir["build/host/lib/*"]
    include.install Dir["include/*"]
  end

  test do
    output = shell_output("#{bin}/picoruby -e \"puts 'Hello, PicoRuby!'\"")
    assert_match "Hello, PicoRuby!", output
  end
end
