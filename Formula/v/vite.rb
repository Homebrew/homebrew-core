class Vite < Formula
  desc "Next generation frontend tooling. It's fast!"
  homepage "https://vitejs.dev/"
  url "https://registry.npmjs.org/vite/-/vite-8.4.6.tgz"
  sha256 "992480effc589ab2426e9826ca054eba13f23baa95fd41d49c833ba204c7187f"
  license "MIT"

  bottle do
    manifest_sha256 "b5045cfb6fd15768b11539f24b7d800ce361f69cff9891367e81ca01a82a0d81"
    sha256 cellar: :any,                 arm64_golden_gate: "d4b903235e27ea12dbe49173d872b5d3c405b50b609fd43cfde6d5d504a0c54d"
    sha256 cellar: :any,                 arm64_tahoe:       "d4b903235e27ea12dbe49173d872b5d3c405b50b609fd43cfde6d5d504a0c54d"
    sha256 cellar: :any,                 arm64_sequoia:     "d4b903235e27ea12dbe49173d872b5d3c405b50b609fd43cfde6d5d504a0c54d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b521b156cd8cf2124de16cce16702f89d8410a20c27f0d9fd7630a03e0ca392d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0916cc082f212a08e0d661c330c809e34a625c5d0a965dc702dd06e67a236785"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: false)
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/vite/node_modules"
    deuniversalize_machos node_modules/"fsevents/fsevents.node" if OS.mac?
  end

  test do
    output = shell_output("#{bin}/vite optimize --force")
    assert_match "Forced re-optimization of dependencies", output

    output = shell_output("#{bin}/vite optimize")
    assert_match "Hash is consistent. Skipping.", output

    assert_match version.to_s, shell_output("#{bin}/vite --version")
  end
end
