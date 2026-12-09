class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.40.0.tgz"
  sha256 "e43571474cd8d03360d6fb4b8992513d67b447c1fa067b8b875f8c56045d41f9"
  license "MIT"

  bottle do
    manifest_sha256 "d059d243961f96c53cc68e34360177e0a682204557d629fbcbdbf7b8c651a099"
    sha256 cellar: :any, arm64_golden_gate: "17f93b18a5252846b84c7d372ce747ea4042a29c2860189572bc65e31b72150e"
    sha256 cellar: :any, arm64_tahoe:       "fd44fa339a8b122c89b168f5c8f4c86a2228a4183a7170b6f677fa9d2584ace0"
    sha256 cellar: :any, arm64_sequoia:     "17f93b18a5252846b84c7d372ce747ea4042a29c2860189572bc65e31b72150e"
    sha256 cellar: :any, arm64_linux:       "47c4f6663530e0e3b32428c84bbed9572dc965b1b84cd28e4465f26b4a2bfd3c"
    sha256 cellar: :any, x86_64_linux:      "489a0b663bed2919232eef0f1ca156600b34ae2b6baa010fb4855601d176c3be"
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
