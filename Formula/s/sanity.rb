class Sanity < Formula
  desc "Command-line interface for Sanity"
  homepage "https://www.sanity.io/"
  url "https://registry.npmjs.org/@sanity/cli/-/cli-8.39.1.tgz"
  sha256 "3a19b8f3228259ee1a2fccfa056070fdd409221d41f1fa3210ef71d84284adfd"
  license "MIT"

  bottle do
    manifest_sha256 "b4e44fa5eaa61757f5ab55a45000d177ea35a1c98cfd07fce0f06840f2c78b07"
    sha256 cellar: :any, arm64_golden_gate: "a5283311cf97005bdbeb96f4be7bede8e7cd61c21caa61a6a4505d4071db379c"
    sha256 cellar: :any, arm64_tahoe:       "a5283311cf97005bdbeb96f4be7bede8e7cd61c21caa61a6a4505d4071db379c"
    sha256 cellar: :any, arm64_sequoia:     "a5283311cf97005bdbeb96f4be7bede8e7cd61c21caa61a6a4505d4071db379c"
    sha256 cellar: :any, arm64_linux:       "d4a6b6bf799fe58145deb705dcb6a88fa41b31ded5bed3248da9fb6bf339de80"
    sha256 cellar: :any, x86_64_linux:      "7410fce191c7ead33ce65bacecb60983390bb6f069f1e4d83a56f4677bd4a27e"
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
