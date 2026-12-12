class ApifyCli < Formula
  desc "Apify command-line interface"
  homepage "https://docs.apify.com/cli/"
  url "https://registry.npmjs.org/apify-cli/-/apify-cli-1.15.0.tgz"
  sha256 "1d9725a680ff13ac20369be55960bf49590f7760c3c329cbe4b130055cbe60cf"
  license "Apache-2.0"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "20ce6d24f1c75b96e1f9305bbc0020100dd6fb98ffb9f93646fb1e6de1991dbe"
    sha256 cellar: :any, arm64_golden_gate: "b93028f906fc44162033e64757f571952337746acd7a6635b28861e6d59c7e3c"
    sha256 cellar: :any, arm64_tahoe:       "b93028f906fc44162033e64757f571952337746acd7a6635b28861e6d59c7e3c"
    sha256 cellar: :any, arm64_sequoia:     "b93028f906fc44162033e64757f571952337746acd7a6635b28861e6d59c7e3c"
    sha256 cellar: :any, arm64_linux:       "e4802cb5bfdec5f4557af467bb6ed54e98d99b665cbf6a5b419819160aea72d2"
    sha256 cellar: :any, x86_64_linux:      "44ce46113006587d1cf03a9cc56539f8ffb5b9277df4d88d2a3f12915ee5aff9"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/apify-cli/node_modules"

    # Remove incompatible pre-built `bare-fs`/`bare-path`/`bare-os`/`bare-url` binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules.glob("{bare-buffer,bare-fs,bare-path,bare-os,bare-url}/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }
  end

  test do
    output = shell_output("#{bin}/apify init -y testing-actor 2>&1")
    assert_includes output, "Success: The Actor has been initialized in the current directory"
    assert_path_exists testpath/"storage/key_value_stores/default/INPUT.json"

    assert_includes shell_output("#{bin}/apify --version 2>&1"), version.to_s
  end
end
