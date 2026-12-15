class ContentfulCli < Formula
  desc "Contentful command-line tools"
  homepage "https://github.com/contentful/contentful-cli"
  url "https://registry.npmjs.org/contentful-cli/-/contentful-cli-4.0.19.tgz"
  sha256 "06f4802777647d0453f57de21fcaf2dc3e3cb3a1b5116f3689b67f08545d322d"
  license "MIT"

  bottle do
    manifest_sha256 "6daee497ab849b3a371fb930c571cfb122df679ab37d0c125015e14825eed4a8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3337da20422dc0d0cb74b214f2052be98620f12beccc52a023faeb32262f096a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3337da20422dc0d0cb74b214f2052be98620f12beccc52a023faeb32262f096a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3337da20422dc0d0cb74b214f2052be98620f12beccc52a023faeb32262f096a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3337da20422dc0d0cb74b214f2052be98620f12beccc52a023faeb32262f096a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e5fcbb1deee672f54772f750e98f57995499b98ddea9b34ea6f6c9ab7f5aec1d"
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
