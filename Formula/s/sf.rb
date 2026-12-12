class Sf < Formula
  desc "Command-line toolkit for Salesforce development"
  homepage "https://developer.salesforce.com/tools/salesforcecli", browsed: "2026-09-05"
  url "https://registry.npmjs.org/@salesforce/cli/-/cli-2.161.16.tgz"
  sha256 "a4d558bf816c5612627196e8cb11c565dc0f4ad612d8217da104d58396f822ad"
  license "BSD-3-Clause"

  livecheck do
    url "https://registry.npmjs.org/@salesforce/cli/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "a852f948753949bf8c82f7a0d69c4218ed53a8b630442ce4e47742b647619ce5"
    sha256 cellar: :any, arm64_golden_gate: "a7f7cbefd054244a96579e813ca7307ada2e9fe188255cab980d5e94edededc4"
    sha256 cellar: :any, arm64_tahoe:       "a7f7cbefd054244a96579e813ca7307ada2e9fe188255cab980d5e94edededc4"
    sha256 cellar: :any, arm64_sequoia:     "a7f7cbefd054244a96579e813ca7307ada2e9fe188255cab980d5e94edededc4"
    sha256 cellar: :any, arm64_linux:       "864696a6ae01032ddd60d174c22ce460a00ba6f3cb586f24da69714d53634bdd"
    sha256 cellar: :any, x86_64_linux:      "11925042706d988166d2c3c4f16d9277de54e82a32e955b0552757558acd3c88"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove incompatible pre-built binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules = libexec/"lib/node_modules/@salesforce/cli/node_modules"
    node_modules.glob("bare-{buffer,fs,path,url}/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }
  end

  test do
    system bin/"sf", "project", "generate", "-n", "projectname", "-t", "empty"
    assert_path_exists testpath/"projectname"
    assert_path_exists testpath/"projectname/config/project-scratch-def.json"
    assert_path_exists testpath/"projectname/README.md"
    assert_path_exists testpath/"projectname/sfdx-project.json"
    assert_path_exists testpath/"projectname/.forceignore"
  end
end
