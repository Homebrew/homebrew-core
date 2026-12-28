class SpectralCli < Formula
  desc "JSON/YAML linter and support OpenAPI v3.1/v3.0/v2.0, and AsyncAPI v2.x"
  homepage "https://stoplight.io/open-source/spectral"
  url "https://registry.npmjs.org/@stoplight/spectral-cli/-/spectral-cli-6.17.1.tgz"
  sha256 "1f44c7e53ee0e89f2b2d8b9c47bf400da17edf8a11eb828e66a233c836ed819a"
  license "MIT"

  bottle do
    manifest_sha256 "ec7e0000ba48aa60a0b5c3838ce0d7c434e6eda7a183214591551fa2c874c2e2"
    sha256 cellar: :any_skip_relocation, all: "b734c594e640772201d207be85dc6b08a1ae7f84cc6e60062f86181a78f3c9a8"
  end

  depends_on "node"

  resource "homebrew-petstore.yaml", :test do
    url "https://raw.githubusercontent.com/OAI/OpenAPI-Specification/b12acf0c/examples/v3.0/petstore.yaml"
    sha256 "7dc119919441597e2b24335d8c8f6d01f1f0b895637f79b35e3863a3c2df9ddf"
  end

  resource "homebrew-streetlights-mqtt.yml", :test do
    url "https://raw.githubusercontent.com/asyncapi/spec/1824379b/examples/streetlights-mqtt.yml"
    sha256 "7e17c9b465437a5a12decd93be49e37ca7ecfc48ff6f10e830d8290e9865d3af"
  end

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove optional fsevents to make an all bottle.
    # Previously we would run scripts (a security risk) which would fail to
    # run `node-gyp rebuild` resulting in npm automatically removing fsevents.
    rm_r libexec/"lib/node_modules/@stoplight/spectral-cli/node_modules/fsevents" if OS.mac?
  end

  test do
    test_config = testpath/".spectral.yaml"
    test_config.write "extends: [\"spectral:oas\", \"spectral:asyncapi\"]"

    testpath.install resource("homebrew-petstore.yaml")
    output = shell_output("#{bin}/spectral lint -r #{test_config} #{testpath}/petstore.yaml")
    assert_match "8 problems (0 errors, 8 warnings, 0 infos, 0 hints)", output

    testpath.install resource("homebrew-streetlights-mqtt.yml")
    output = shell_output("#{bin}/spectral lint -r #{test_config} #{testpath}/streetlights-mqtt.yml")
    assert_match "7 problems (0 errors, 6 warnings, 1 info, 0 hints)", output

    assert_match version.to_s, shell_output("#{bin}/spectral --version")
  end
end
