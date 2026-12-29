class Haraka < Formula
  desc "Fast, highly extensible, and event driven SMTP server"
  homepage "https://haraka.github.io/"
  url "https://registry.npmjs.org/Haraka/-/Haraka-3.6.1.tgz"
  sha256 "01ccb0e99d78f5cb5b9c8007bfd3a18d34a5ff05816297579bf89662bf06c836"
  license "MIT"

  bottle do
    manifest_sha256 "43c8954cadeeb8a8db93e6629b9a93502665c6def0997d9984ae23838c711ad1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f0d5b8f5c9c62589904ab534d98dd47d36821d4c591908b544e1dabc789946ae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d0fcd19a2368cf0e37bd2b4ba39661d2644b346bd0275bcb64ff2c1dbd2efdc0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c95fd38f200decb909c2aaec7550ac3fe0e34937e0f91d24c0728311cf73e94c"
    sha256 cellar: :any,                 arm64_linux:       "7ff28a6c725bd2205f126114be5a130dbbd178afdc221316e31904b136e43ea2"
    sha256 cellar: :any,                 x86_64_linux:      "d81ee0366922c8827968ccb30fb44db9f24482291fccab84568f9f90ada75abf"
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
