class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-28.0.2.tgz"
  sha256 "66dfc69f436a46aea9f289097e5b93ee54ad42d2762528ae2f9ecde0605f47c0"
  license "MIT"

  bottle do
    manifest_sha256 "45777d9e1c15277ffc7f1869eb1522fb3d34d34b193c79104db7ddddc999e5dc"
    sha256 cellar: :any, arm64_golden_gate: "9c31844bfcb5960507cf4b6189aee44e8cffb8310fd3f21df0e9c293be8ad182"
    sha256 cellar: :any, arm64_tahoe:       "1993e7444a1244eed3485a0da21aeda8f46411f001fa32879556e5948af7c79a"
    sha256 cellar: :any, arm64_sequoia:     "e2aa02e54783ef7020e5dce730d1ec3fe93a7c5df475dc50402adde55cb5cde8"
    sha256 cellar: :any, arm64_linux:       "70f17c031aba21f5edbaae4013fe0bfe6b598796c882b7c9c7107f4028d609de"
    sha256 cellar: :any, x86_64_linux:      "39b746a79b618c05bb3dc64176f5c58b211cba55e50066a73c7a8ebf97c84935"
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
