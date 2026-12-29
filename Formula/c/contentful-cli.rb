class ContentfulCli < Formula
  desc "Contentful command-line tools"
  homepage "https://github.com/contentful/contentful-cli"
  url "https://registry.npmjs.org/contentful-cli/-/contentful-cli-4.0.20.tgz"
  sha256 "a98641e789a91950817ddadeb506c907250cf1cc307055140f67af37099bf977"
  license "MIT"

  bottle do
    manifest_sha256 "998d476cc2ea5181eba6416cc9580b0a40c6ca062aaedd8ae831b2aecec4ed17"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5785384f2cd7b7eb455fbf6a5707668f03dd7f6e28e3c738ceb14927255b1c72"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5785384f2cd7b7eb455fbf6a5707668f03dd7f6e28e3c738ceb14927255b1c72"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5785384f2cd7b7eb455fbf6a5707668f03dd7f6e28e3c738ceb14927255b1c72"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5785384f2cd7b7eb455fbf6a5707668f03dd7f6e28e3c738ceb14927255b1c72"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "55d9f7ac68402eaddec341caff2b978bc91c2c6afb068386dacdf82aa90b7c46"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    # The npm release is already transpiled; do not install its native build-only compiler.
    package_json = JSON.parse((buildpath/"package.json").read)
    package_json.fetch("dependencies").delete("typescript")
    (buildpath/"package.json").atomic_write(JSON.generate(package_json))

    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    output = shell_output("#{bin}/contentful space list 2>&1", 1)
    assert_match "🚨  Error: You have to be logged in to do this.", output
    assert_match "You can log in via contentful login", output
    assert_match "Or provide a management token via --management-token argument", output
  end
end
