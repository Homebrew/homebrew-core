class SafeChain < Formula
  desc "Malware protection for npm, yarn, pnpm, pip, uv and other package managers"
  homepage "https://github.com/AikidoSec/safe-chain"
  url "https://registry.npmjs.org/@aikidosec/safe-chain/-/safe-chain-1.5.32.tgz"
  sha256 "4e971d41eaa6f6a0a44c3314b9564efeb484cdc079b26dd9bccf8c985bf3543d"
  license "AGPL-3.0-or-later"

  bottle do
    manifest_sha256 "3171c5dbf94672435d56c96b9e9018514cf174c34d8aa88de4f4d3fc2d52721b"
    sha256 cellar: :any_skip_relocation, all: "4fd67470997cd46a8b8bd04c60df5aeaddb95d88a530bee3540f9042d6c17eb7"
  end

  depends_on "node"

  # The test starts a local proxy, which the network sandbox blocks.
  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  def caveats
    <<~EOS
      To wrap your package managers with safe-chain, run:
        safe-chain setup
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/safe-chain --version")

    (testpath/".safe-chain/malwareDatabase_npm.json").write <<~JSON
      [
        {
          "package_name": "evil-pkg",
          "version": "1.0.0",
          "reason": "MALWARE"
        }
      ]
    JSON
    ENV["SAFE_CHAIN_MALWARE_LIST_BASE_URL"] = "http://localhost:#{free_port}"

    output = shell_output("#{bin}/aikido-npm install evil-pkg@1.0.0 2>&1", 1)
    assert_match "Malicious changes detected:\n - evil-pkg@1.0.0", output
  end
end
