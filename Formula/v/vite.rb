class Vite < Formula
  desc "Next generation frontend tooling. It's fast!"
  homepage "https://vitejs.dev/"
  url "https://registry.npmjs.org/vite/-/vite-8.4.4.tgz"
  sha256 "8a387f5517df1a0252a493749654ebf5061f8f9704b8ad6578725c4896445146"
  license "MIT"

  bottle do
    manifest_sha256 "b8b6ed4330adf3ae4d85aeb5f3db5b658258ea981e5ffd921c150b2d51ca32a3"
    sha256 cellar: :any,                 arm64_golden_gate: "b4178cffd2dbeb22c0be3bbadcb1b63f338cda3e5177c4dcf8bb867aa81c344f"
    sha256 cellar: :any,                 arm64_tahoe:       "b4178cffd2dbeb22c0be3bbadcb1b63f338cda3e5177c4dcf8bb867aa81c344f"
    sha256 cellar: :any,                 arm64_sequoia:     "b4178cffd2dbeb22c0be3bbadcb1b63f338cda3e5177c4dcf8bb867aa81c344f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1403234d924f529937ed548a176c32399ce9ceff94d5a44b1a7068f2d855797e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2cd6f09c529e58317ebbf7d02a9c2943bd02f5af5fd267fa175b8aaa60cedf85"
  end

  depends_on "node"

  allow_network_access! :build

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
