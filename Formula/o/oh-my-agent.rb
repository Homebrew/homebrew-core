class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-28.0.2.tgz"
  sha256 "66dfc69f436a46aea9f289097e5b93ee54ad42d2762528ae2f9ecde0605f47c0"
  license "MIT"

  bottle do
    manifest_sha256 "0a75cadc7668c83f51954867bd9d86d23974dbf176bb47a10eafa6f8fb333567"
    sha256 cellar: :any, arm64_golden_gate: "ea147c6d57dab9f6dcda9da6b5fc4f0d7311b5d1f240b26afc30889e1dc8ff5b"
    sha256 cellar: :any, arm64_tahoe:       "3ad4537c80b4616bc2d3de58d75b7072ca5167181dc7c99eb7b44386e4bef51a"
    sha256 cellar: :any, arm64_sequoia:     "bfc799348c510e4530e0a29fb6980971e75577c7e0e1a0a2af74e205fdfcc137"
    sha256 cellar: :any, arm64_linux:       "05575fb41f14fe3c2c889f2c9e53fd09d553088e61c4d67626818ae3621286eb"
    sha256 cellar: :any, x86_64_linux:      "e31587c83ce6d300516a530fe8420090ecce3350e907d3a536277e4086df8860"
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
