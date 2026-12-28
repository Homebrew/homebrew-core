class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-29.15.1.tgz"
  sha256 "b821edb1ee9e68fd49a6f20e315c7ff48ccee47c362b33ca5962d8f884f7067e"
  license "MIT"

  bottle do
    manifest_sha256 "d6e3c7d7997bfc9cf4e6d805111e60c453cb37d7c6a7e49c47056587a38f8084"
    sha256 cellar: :any, arm64_golden_gate: "6d5750b4c2ec46bd4b0c0afe0d4f9dae7017eb4bcd4cd817c1707b068d6a6f0e"
    sha256 cellar: :any, arm64_tahoe:       "bcba5eeb53031e9e3584364172868eb937708892dabfc0135c4a9bdaca223f95"
    sha256 cellar: :any, arm64_sequoia:     "da75f828f1c7b877909bc0b2148f5a0db0ceff0d5676615ab5cc6189603e7a84"
    sha256 cellar: :any, arm64_linux:       "0ef4fd6e182ac6ba9f5240123e0aa498f21c33f977ee7572be20927770a6a6ed"
    sha256 cellar: :any, x86_64_linux:      "1dcf005b09a7028d7ce74cf0415b67a4d8080a876e684567c0a1a8419e3668f6"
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
