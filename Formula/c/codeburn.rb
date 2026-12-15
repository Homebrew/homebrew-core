class Codeburn < Formula
  desc "See where your AI coding tokens go - by task, tool, model, and project"
  homepage "https://codeburn.app/"
  url "https://registry.npmjs.org/codeburn/-/codeburn-0.9.29.tgz"
  sha256 "7ac5268110cd8df5e1053e5082554f1c56fa3a98c5b055db6c2e3631137b7a5d"
  license "MIT"

  bottle do
    manifest_sha256 "c2fa54fb92672682bdf249d1cf90e33e8b61693ac5ad9822c0fd706b5a92819d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c03b3291bc40ce1d7bf2c9961243ef1ea46149f64df25e3a3f3feb19698a9f4d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c03b3291bc40ce1d7bf2c9961243ef1ea46149f64df25e3a3f3feb19698a9f4d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c03b3291bc40ce1d7bf2c9961243ef1ea46149f64df25e3a3f3feb19698a9f4d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "958f58d7c823d72b774188bc0049f887260ab056ddd179403401d49aadcce26a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "958f58d7c823d72b774188bc0049f887260ab056ddd179403401d49aadcce26a"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir["#{libexec}/bin/*"]
  end

  test do
    output = shell_output("#{bin}/codeburn report --period today --format json")
    assert_match "\"generated\"", output
    assert_match "\"period\":", output
    assert_match "\"overview\"", output
  end
end
