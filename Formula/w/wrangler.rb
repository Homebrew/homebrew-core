class Wrangler < Formula
  desc "CLI tool for Cloudflare Workers"
  homepage "https://developers.cloudflare.com/workers/"
  url "https://registry.npmjs.org/wrangler/-/wrangler-4.172.0.tgz"
  sha256 "727dc92ebd0621d0377363bf75b5b5b8e08ed4013732f9ffed719936512ebc8a"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "ba6ece49686d401c10d29323c41f0307ee59d012635abe9a24671fa34e38cebe"
    sha256 cellar: :any, arm64_golden_gate: "baf89e9e264bee78b998e1b0afe2cc951a8cc058eec96eb2dbae91d571d439d2"
    sha256 cellar: :any, arm64_tahoe:       "baf89e9e264bee78b998e1b0afe2cc951a8cc058eec96eb2dbae91d571d439d2"
    sha256 cellar: :any, arm64_sequoia:     "baf89e9e264bee78b998e1b0afe2cc951a8cc058eec96eb2dbae91d571d439d2"
    sha256 cellar: :any, arm64_linux:       "96a5754c0ee6a2209992fe564795a14071ab3a6b9f52734ffcc055ea9a302913"
    sha256 cellar: :any, x86_64_linux:      "d4eb4892be003088a1fafc4404066a935ad9bcbc17c0546fcfbde504c91d573f"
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
