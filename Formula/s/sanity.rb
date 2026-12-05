class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.39.0.tgz"
  sha256 "49e047bcc5d094602906ab9073cae0882a1aff2ec22f6c59a745315b505bcd80"
  license "MIT"

  bottle do
    manifest_sha256 "21bb5a38607785d92ff53071b3479e4c1de71cf730c0ec37f739601dd23bac28"
    sha256 cellar: :any, arm64_golden_gate: "a54e99c2577be45d2854235a7817ad3528c36308df0f98b6b12e8fe3df620bb0"
    sha256 cellar: :any, arm64_tahoe:       "a54e99c2577be45d2854235a7817ad3528c36308df0f98b6b12e8fe3df620bb0"
    sha256 cellar: :any, arm64_sequoia:     "a54e99c2577be45d2854235a7817ad3528c36308df0f98b6b12e8fe3df620bb0"
    sha256 cellar: :any, arm64_linux:       "42d3d23a4911db1ef77ec06a8209f365ba90de2199c37766c5baf9a33bd7c859"
    sha256 cellar: :any, x86_64_linux:      "532e5fdb635c4aea6b8a3923340da567f0e766a6f84ba9578f5d4d2af40fc258"
  end

  depends_on "node"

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
