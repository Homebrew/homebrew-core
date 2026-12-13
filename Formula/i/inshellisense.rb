class Inshellisense < Formula
  desc "IDE style command-line auto complete"
  homepage "https://github.com/microsoft/inshellisense"
  url "https://registry.npmjs.org/@microsoft/inshellisense/-/inshellisense-0.1.1.tgz"
  sha256 "31ba5fde034a7540fc80b6ed83bc07be87d36808f59118bde1759f87eac3913b"
  license "MIT"

  bottle do
    manifest_sha256 "c9ad9626083710901404f27c428531f130360be2d52bcb84cb770075de1c5dc7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e84fe14e59e102f20761de649144aef5a3c577312d283e9f9664dc0e4bd5799e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e84fe14e59e102f20761de649144aef5a3c577312d283e9f9664dc0e4bd5799e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e84fe14e59e102f20761de649144aef5a3c577312d283e9f9664dc0e4bd5799e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "49b8f948e8d803ede6cfee4de1b540bf2671ce05b9cbcd11153b3292509922c4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "05775543adcf014300b3b539c1255e6ee3a21699b4aa46ef2b16c16f6cf22742"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match "inshellisense session", shell_output("#{bin}/is --check")
  end
end
