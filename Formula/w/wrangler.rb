class Wrangler < Formula
  desc "CLI tool for Cloudflare Workers"
  homepage "https://developers.cloudflare.com/workers/"
  url "https://registry.npmjs.org/wrangler/-/wrangler-4.173.0.tgz"
  sha256 "14000dfb885dc6fa8157c84697c594cf90af3d4287c75688bbf3223cfc1aaeb7"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "4963ac372706b4e6f04b8958381d5871806216dc072a1cded9712cd93745652f"
    sha256 cellar: :any, arm64_golden_gate: "f48413b76edc5b5cbb1b214f0c64070ab4e10d573c8c56954ba0f090909d4eaf"
    sha256 cellar: :any, arm64_tahoe:       "f48413b76edc5b5cbb1b214f0c64070ab4e10d573c8c56954ba0f090909d4eaf"
    sha256 cellar: :any, arm64_sequoia:     "f48413b76edc5b5cbb1b214f0c64070ab4e10d573c8c56954ba0f090909d4eaf"
    sha256 cellar: :any, arm64_linux:       "6bda6084b8174b590809bd139395e9a8d0921cf5cd188a060641d352fda5a424"
    sha256 cellar: :any, x86_64_linux:      "8b5f252821690fb096e13f9dbd5aaa27c321fd25a3cd3d54f7bdc86b78752928"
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
