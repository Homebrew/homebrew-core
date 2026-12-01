class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-25.0.1.tgz"
  sha256 "ff9f7bdce985c56cca08b4078dda123082d3ff02ec681eaf6f0cec7658c3dc27"
  license "MIT"

  bottle do
    manifest_sha256 "62aa2339aa580da8488e4d9388fa656af22156964a36492a1b6d39ca40ff0d1b"
    sha256 cellar: :any, arm64_golden_gate: "7ec985430413c1e86cec5417577c90f5d1e42969c7d5d04eda25546170d8c650"
    sha256 cellar: :any, arm64_tahoe:       "59b19e889d29aec8b6a94b656f5c34cbd4f33c617cfe83ed45c872aa803757c0"
    sha256 cellar: :any, arm64_sequoia:     "1b97a5adc88eb62093b209248dcdd5b4eb33419b18b95b7f76ea47c405b4d50a"
    sha256 cellar: :any, arm64_linux:       "590cc73c695079ec74fbe23c3b586f460dc07c85181895f76d719e9b0db342d4"
    sha256 cellar: :any, x86_64_linux:      "f575635648df23628dcad85154600153e68b405874887510cb6f704c0d3db954"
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
