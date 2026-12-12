class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.1.6.tgz"
  sha256 "94678b737fb8f9d0f8ff2f3df1e4027af2987cc6353b1939b44b4c7007eaa1bf"
  license "MIT"

  bottle do
    manifest_sha256 "7ad59856166eacee8c1435ae808604a422e14e6bc872978f8d8a696b5da01d0b"
    sha256 cellar: :any, arm64_golden_gate: "d9026df030caf5e12cd3254891af324b947ae0fe33dd35c45e17080592f0db9d"
    sha256 cellar: :any, arm64_tahoe:       "ba5f051b409f53f95fc31e61696fa16b82142ed92af9f1e9319db445ea8e01f8"
    sha256 cellar: :any, arm64_sequoia:     "ea99692e5cc56f9fa444c12ea771d04538fe2ba88d7fba906aaf430b40c97f49"
    sha256 cellar: :any, arm64_linux:       "be652f0ec8cfbb534b2031f4791d5c9c408017b476aa237965cd0a074140cc7d"
    sha256 cellar: :any, x86_64_linux:      "8c4e5636d6c9e431ce05e0345c160ee788076360575ca16a95e7f11b6ec50386"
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
