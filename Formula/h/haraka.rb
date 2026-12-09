class Haraka < Formula
  desc "Fast, highly extensible, and event driven SMTP server"
  homepage "https://haraka.github.io/"
  url "https://registry.npmjs.org/Haraka/-/Haraka-3.5.2.tgz"
  sha256 "e798b72df4ae1366424efd575c843176c07b4e0a2ee5739ab9c882468ae51fa3"
  license "MIT"

  bottle do
    manifest_sha256 "4a4d22096508236213961be5dc23077b3fb24b4d8e90824157c49e6de80a5fcb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9eeab68d4354f4de0c6670fbea901f926e268712740e9f2db4241cfaf2b9d746"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6eabaa3e884ebe2df17634f97af86afe058da41e86426aba6ef67aa0d01548e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8daffcba22e42a66e362ebc46e1e219b1150a5508e25617d485187a47036580c"
    sha256 cellar: :any,                 arm64_linux:       "4d32c0893f17fc0334e2e043f59ab1912cfffdfbc079dfc392f56ca650b3f5f1"
    sha256 cellar: :any,                 x86_64_linux:      "633bda787ecc31108b1c59d2b62fc0a43d13655a21c585138243a05c56e2d950"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    cd libexec/"lib/node_modules/Haraka/node_modules/haraka-plugin-syslog" do
      rm_r "prebuilds"
      system "npm", "run", "build"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/haraka --version")

    system bin/"haraka", "--install", testpath/"config"
    assert_path_exists testpath/"config/README"

    output = shell_output("#{bin}/haraka --list")
    assert_match "plugins/auth", output
  end
end
