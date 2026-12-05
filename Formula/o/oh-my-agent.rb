class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-25.2.2.tgz"
  sha256 "2d0da5804ac123c1302ad68253e5de923851a2b4e6b5a2e79b04f36861073b52"
  license "MIT"

  bottle do
    manifest_sha256 "bd25432c82babe1ac3f766f2c75b5113e6dbecda042a5f40bc43c7ee8c5c1bde"
    sha256 cellar: :any, arm64_golden_gate: "32aee20393d4457b999192bcd163f88f8632d1f474b2412d8ea841e691e87684"
    sha256 cellar: :any, arm64_tahoe:       "75b58e4010326cbed92b0bb75b1600d765cf19be938fa7b48d5df95dd5c21949"
    sha256 cellar: :any, arm64_sequoia:     "9f9a0dbe93e385254f01a38139e575ae3d508bdcd7ba534b87d4589d83aa95fd"
    sha256 cellar: :any, arm64_linux:       "7ac75780184e8fefd0189578c8251d96228fb6cf376b0108271888ed3b3b4bd1"
    sha256 cellar: :any, x86_64_linux:      "c0a87e7dda59d2d1a968ae9902b1da7dfe6b6879a2b5d4ba88a079b9ce1e848d"
  end

  depends_on "node"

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
