class Wrangler < Formula
  desc "CLI tool for Cloudflare Workers"
  homepage "https://developers.cloudflare.com/workers/"
  url "https://registry.npmjs.org/wrangler/-/wrangler-4.173.0.tgz"
  sha256 "14000dfb885dc6fa8157c84697c594cf90af3d4287c75688bbf3223cfc1aaeb7"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "03f525de8a73057a6d4628eda07cdac5b84f9f5e76c09f34d08113cae5621f20"
    sha256 cellar: :any, arm64_golden_gate: "6054aca363e62548cb1643675435271e3e0a934a9becd5763e226fb2d68cdf08"
    sha256 cellar: :any, arm64_tahoe:       "6054aca363e62548cb1643675435271e3e0a934a9becd5763e226fb2d68cdf08"
    sha256 cellar: :any, arm64_sequoia:     "6054aca363e62548cb1643675435271e3e0a934a9becd5763e226fb2d68cdf08"
    sha256 cellar: :any, arm64_linux:       "8450869d41de9601d7ce42626433dd06e65530acac57b2fbfa8399b4535d643a"
    sha256 cellar: :any, x86_64_linux:      "5ebdb6526499cce49c2f3d452808281ecc7fb45c22a08151c313bb6f5c9f38e2"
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
