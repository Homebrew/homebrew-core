class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.46.1.tgz"
  sha256 "7c7aeb90873651400d818eb955cf99ca049aaf0792a49826607b2723946c1fe4"
  license "MIT"

  bottle do
    manifest_sha256 "dd9d723af146b24144689cfeff2f7e255a60962d31bdf2e71246246b855e3694"
    sha256 cellar: :any, arm64_golden_gate: "caabcd8259b4e355475bbc1a5aed12dc9761df2bf929d102af6449f65c88637a"
    sha256 cellar: :any, arm64_tahoe:       "caabcd8259b4e355475bbc1a5aed12dc9761df2bf929d102af6449f65c88637a"
    sha256 cellar: :any, arm64_sequoia:     "caabcd8259b4e355475bbc1a5aed12dc9761df2bf929d102af6449f65c88637a"
    sha256 cellar: :any, arm64_linux:       "38bf06ceebe59a6b49f7fb453bfccf2730d80242bb3865f35a19dadeac1bd2f1"
    sha256 cellar: :any, x86_64_linux:      "1c3a76c13492139133ddfa6d031314da34ad5a6f231a376fbfa309f9872d4222"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/@sanity/cli/node_modules"
    # Remove incompatible pre-built `bare-fs`/`bare-path`/`bare-os`/`bare-url` binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules.glob("{bare-buffer,bare-fs,bare-path,bare-os,bare-url}/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }

    deuniversalize_machos node_modules/"fsevents/fsevents.node" if OS.mac?
  end

  test do
    ENV["HOME"] = testpath
    ENV["CI"] = "1"
    ENV.delete "SANITY_AUTH_TOKEN"

    output = shell_output("#{bin}/sanity debug")
    assert_match "Not logged in", output
    assert_match "No project found", output
  end
end
