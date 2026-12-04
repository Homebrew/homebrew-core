class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.38.0.tgz"
  sha256 "d804ad75c48884773c2cdef89b446e3fb954ed8412a4951524a8eb280b85703d"
  license "MIT"

  bottle do
    manifest_sha256 "530953e2e0af503e2a45ec5e54fe8e9fd627da520371c9a12d3808372df7c72b"
    sha256 cellar: :any, arm64_golden_gate: "84317c7fca7d77219488909d87ada99189fa083602c0e9e9a211085fa30abb9b"
    sha256 cellar: :any, arm64_tahoe:       "84317c7fca7d77219488909d87ada99189fa083602c0e9e9a211085fa30abb9b"
    sha256 cellar: :any, arm64_sequoia:     "84317c7fca7d77219488909d87ada99189fa083602c0e9e9a211085fa30abb9b"
    sha256 cellar: :any, arm64_linux:       "c59d543749560dc8076fc50ada6a0b3ba1534c72c9a15151877ad52ed87fddb4"
    sha256 cellar: :any, x86_64_linux:      "a5cbc6b3bb2f3750d60d569d785ba991d031664c5939d9a30f22fc1499164706"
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
