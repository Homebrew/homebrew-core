class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.39.0.tgz"
  sha256 "49e047bcc5d094602906ab9073cae0882a1aff2ec22f6c59a745315b505bcd80"
  license "MIT"

  bottle do
    manifest_sha256 "1edfed7ead0aa4f89c2fa6a33969736acf641c68649969999389413b4b5b4804"
    sha256 cellar: :any, arm64_golden_gate: "3d75a037dfb43657c1db7ac4ff2b7188f6ad78c151ac90b6c28780c7c2074350"
    sha256 cellar: :any, arm64_tahoe:       "3d75a037dfb43657c1db7ac4ff2b7188f6ad78c151ac90b6c28780c7c2074350"
    sha256 cellar: :any, arm64_sequoia:     "3d75a037dfb43657c1db7ac4ff2b7188f6ad78c151ac90b6c28780c7c2074350"
    sha256 cellar: :any, arm64_linux:       "a64898075f039310f8d6a901ef67cb1ec924a932ff5dc744f0cadb6bcd93d3bd"
    sha256 cellar: :any, x86_64_linux:      "3ab11843bd33a6ff8b2771400f31659a9e4f207cb01ddd9cb4256783e0339c8b"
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
