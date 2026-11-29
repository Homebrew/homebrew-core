class OhMyAgent < Formula
  desc "Portable multi-agent harness for .agents-based skills and workflows"
  homepage "https://firstfluke.com/oh-my-agent/"
  url "https://registry.npmjs.org/oh-my-agent/-/oh-my-agent-23.0.2.tgz"
  sha256 "375fe84494419a22231b310cd8bff77bf0d70a42312d0961430b638efba8aaa3"
  license "MIT"

  bottle do
    manifest_sha256 "3decb898ee8b55ea1010207aaeae419b29d0d13669ce92e9609db097e4891e29"
    sha256 cellar: :any, arm64_golden_gate: "f043d772d3e5dca3e4e26b89941d2cf93d2471d842dc03327e5e1497dab4f483"
    sha256 cellar: :any, arm64_tahoe:       "fd48dd24dff340dbc7552a8e4000f95c1a3e8a8dda65a0fa204231b91c871f50"
    sha256 cellar: :any, arm64_sequoia:     "1d986aa707f630756e0f2edfc03d9bc47faf5b2349bd975d1135aad546d355f8"
    sha256 cellar: :any, arm64_linux:       "665e8b77c19640ee0044d53ec4f2825946708f8d060ce2db1df9358137248a77"
    sha256 cellar: :any, x86_64_linux:      "37a83d17827db9cd8a2886c8c280ddbb703a190b8ab33e7e2abfc7a9bfaf81cf"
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
