class Worldmonitor < Formula
  desc "Command-line client for the World Monitor global intelligence API"
  homepage "https://worldmonitor.app/docs/cli"
  url "https://registry.npmjs.org/worldmonitor/-/worldmonitor-0.2.3.tgz"
  sha256 "f4544252d965db8b1702f83edd73a33ee2d5dc75a11b02e58e688bf88a17b056"
  license "MIT"

  bottle do
    manifest_sha256 "b1d35a624ba31b6781fa1a8bca4215e54638275f267dd79bd22b99fb99cc09aa"
    sha256 cellar: :any_skip_relocation, all: "f37115a4630c94c3c3ceac8e4238c2a313c77b95566b50096f87c1d18419d79b"
  end

  depends_on "node"

  allow_network_access! :test

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/worldmonitor --version")
    assert_match version.to_s, shell_output("#{bin}/wm --version")

    output = shell_output("#{bin}/worldmonitor call get_sources --view summary --timeout 15000")
    result = JSON.parse(output).fetch("structuredContent")
    assert_equal "summary", result.fetch("view")
    assert_operator result.fetch("summary").fetch("providerCount"), :>, 0
  end
end
