class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-27.9.0.tgz"
  sha256 "bdcf109a304a30628790db0601f702c2fa474e7bc07150356e03fe74ae288ad8"
  license "MIT"

  bottle do
    manifest_sha256 "29d9801bc73e1e189a4287e87a589cbdb203a4cecac745569e2c7ac0e3215c1b"
    sha256 cellar: :any, arm64_golden_gate: "55b23a846d59bf8b275282a4cdf80e0640f20fb2f8741521254f867da09f7507"
    sha256 cellar: :any, arm64_tahoe:       "8ea3900ed4fc828a79c40b76c7b46f821ee7d7a278129afca8a0ba94f50fc651"
    sha256 cellar: :any, arm64_sequoia:     "d895503d09837a4359d63e45fe8d42d157441492bb6bc3e8ed4d977ea034d3a9"
    sha256 cellar: :any, arm64_linux:       "51da59740d8074c7df9e5faf6fe1104dd73a3a216ba65e96789dafdc7aa2e02d"
    sha256 cellar: :any, x86_64_linux:      "c7ba871c1a5153c33b15b095547acc074e53489f90b9836871129bfd8b223086"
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
