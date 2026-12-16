class Inshellisense < Formula
  desc "IDE style command-line auto complete"
  homepage "https://github.com/microsoft/inshellisense"
  url "https://registry.npmjs.org/@microsoft/inshellisense/-/inshellisense-0.1.2.tgz"
  sha256 "9864581bbdeeb25e8463790bcb2267ac91c315974f841a115ffb531602cf12b5"
  license "MIT"

  bottle do
    manifest_sha256 "b124ae6d89a7ce3cd4a03454ee6328f93242846d3821825955d05382e6f67653"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7769e9677988b751f31a8d1376b5b6c639a0c75c25920f7c9c8b71f99c18b178"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7769e9677988b751f31a8d1376b5b6c639a0c75c25920f7c9c8b71f99c18b178"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7769e9677988b751f31a8d1376b5b6c639a0c75c25920f7c9c8b71f99c18b178"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4b60d8eef4eceb13198af3374a3b54bbe143da3fa3f5cc62631f8cea97e28907"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e153b778937e8975df59eb6935c515d3f04832da70d13e8d42b302132f04fecb"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match "inshellisense session", shell_output("#{bin}/is --check")
  end
end
