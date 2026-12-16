class Sf < Formula
  desc "Command-line toolkit for Salesforce development"
  homepage "https://developer.salesforce.com/tools/salesforcecli", browsed: "2026-09-05"
  url "https://registry.npmjs.org/@salesforce/cli/-/cli-2.162.7.tgz"
  sha256 "c617228feb484611793d9322a7593bd3a255c76f159a37df4371323fdf39f4c4"
  license "BSD-3-Clause"

  livecheck do
    url "https://registry.npmjs.org/@salesforce/cli/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "630d79240a281b1e5ec198d874c1f96e28188bf4195bbafeb31952c45fc0abd9"
    sha256 cellar: :any, arm64_golden_gate: "c781204ebf5ac9684e1f93658714b531cbfc53938d8613210edfc2b805296b35"
    sha256 cellar: :any, arm64_tahoe:       "c781204ebf5ac9684e1f93658714b531cbfc53938d8613210edfc2b805296b35"
    sha256 cellar: :any, arm64_sequoia:     "c781204ebf5ac9684e1f93658714b531cbfc53938d8613210edfc2b805296b35"
    sha256 cellar: :any, arm64_linux:       "32aec43e8d9e1e74393980cee29c1631a96991111f11973a910fdacc817560ac"
    sha256 cellar: :any, x86_64_linux:      "b1ef3f247a292c3c73138d18a48d2ce49fd69582274fcfda7d9af8403854e9a2"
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
