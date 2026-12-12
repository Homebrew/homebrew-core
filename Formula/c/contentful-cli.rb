class ContentfulCli < Formula
  desc "Contentful command-line tools"
  homepage "https://github.com/contentful/contentful-cli"
  url "https://registry.npmjs.org/contentful-cli/-/contentful-cli-4.0.17.tgz"
  sha256 "7d162f1ceda9646109336be6f220383bb96d22c8789d99cdae0abea2df71b915"
  license "MIT"

  bottle do
    manifest_sha256 "7c9e636685f524750aca15cc1add6e1c6da3f718312c2d3df23e9a41dea5ba8b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a17de4101bd1d117bcfb1cbbd319db632babf7d9251182b1767579b83b0ed337"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a17de4101bd1d117bcfb1cbbd319db632babf7d9251182b1767579b83b0ed337"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a17de4101bd1d117bcfb1cbbd319db632babf7d9251182b1767579b83b0ed337"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a17de4101bd1d117bcfb1cbbd319db632babf7d9251182b1767579b83b0ed337"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3c90fb5742f90914e3647f2d40d18b80eb7d48337115a4e95880db0910d7860b"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    # The npm release is already transpiled; do not install its native build-only compiler.
    package_json = JSON.parse((buildpath/"package.json").read)
    package_json.fetch("dependencies").delete("typescript")
    (buildpath/"package.json").atomic_write(JSON.generate(package_json))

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
