class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-28.0.10.tgz"
  sha256 "39c03d94bd4f711c3d2c2edada710bdb90ffdc20db78bb037af28360fcbe7d34"
  license "MIT"

  bottle do
    manifest_sha256 "9776ad841230cc5feaa2c42b8513050e3028a9998b043210a183b2d407e81293"
    sha256 cellar: :any, arm64_golden_gate: "7ac9c29385b26678b77af079a1a5b65b97d6d46e6adf6d9ab41e253d2034cf0d"
    sha256 cellar: :any, arm64_tahoe:       "2849345ff4a1c04beb75c4fb12977fb2c412197349fda3732eae4975306c93a1"
    sha256 cellar: :any, arm64_sequoia:     "f945c563a7313e97bf69259c0be8189de61723120ed3a683c685b3ce65ceba58"
    sha256 cellar: :any, arm64_linux:       "c50af06bdb11f8d47f4d616918c38be2052c1284cb402f2f179f2b05d5104e9f"
    sha256 cellar: :any, x86_64_linux:      "06bb69cdb9258892d85d2da5bfaa84015ed97009de6261309377efcb76b0faf2"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args

    node_modules = libexec/"lib/node_modules/oh-my-agent/node_modules"
    # Remove incompatible pre-built `bare-fs`/`bare-os`/`bare-path`/`bare-url` binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules.glob("{bare-fs,bare-os,bare-path,bare-url}/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }

    rm_r(node_modules.glob("better-sqlite3/prebuilds/*"))
    cd(node_modules/"better-sqlite3") { system "npm", "run", "build-release" }

    bin.install_symlink Dir[libexec/"bin/*"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oh-my-agent --version")

    output = JSON.parse(shell_output("#{bin}/oh-my-agent memory init --json"))
    assert_empty output["updated"]
    assert_path_exists testpath/".agents/state/memories/orchestrator-session.md"
    assert_path_exists testpath/".agents/state/memories/task-board.md"
  end
end
