class Wrangler < Formula
  desc "CLI tool for Cloudflare Workers"
  homepage "https://developers.cloudflare.com/workers/"
  url "https://registry.npmjs.org/wrangler/-/wrangler-4.171.1.tgz"
  sha256 "b62d72e9ca97f97983c973f15922bde8c4a7ddc0c9f4d60fa08be4e9a9c7acce"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "f5e8397fb0b0efa2723ce4f312d6ef60cccabb1c99a19d8dd18a6c31bb0512ce"
    sha256 cellar: :any, arm64_golden_gate: "1cecf9160912250ad1952025ffa68b33bd0a8c168e4c669a9b14261cfbe2c712"
    sha256 cellar: :any, arm64_tahoe:       "1cecf9160912250ad1952025ffa68b33bd0a8c168e4c669a9b14261cfbe2c712"
    sha256 cellar: :any, arm64_sequoia:     "1cecf9160912250ad1952025ffa68b33bd0a8c168e4c669a9b14261cfbe2c712"
    sha256 cellar: :any, arm64_linux:       "807636b9d695e92202c936ff759d509210936ccb9bafd4da97c099fb4319d3e9"
    sha256 cellar: :any, x86_64_linux:      "d7b4d6cab89d25a4621a2b3e831fe584d4a563b98c235962264ef0d5f65f5f6e"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir["#{libexec}/bin/wrangler*"]

    node_modules = libexec/"lib/node_modules/wrangler/node_modules"
    deuniversalize_machos node_modules/"fsevents/fsevents.node" if OS.mac?

    generate_completions_from_executable(bin/"wrangler", "complete", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/wrangler -v")
    assert_match "Required Worker name missing", shell_output("#{bin}/wrangler secret list 2>&1", 1)
  end
end
