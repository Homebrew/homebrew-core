class Chainsaw < Formula
  desc "Rapidly Search and Hunt through Windows Forensic Artefacts"
  homepage "https://github.com/WithSecureLabs/chainsaw"
  url "https://github.com/WithSecureLabs/chainsaw/archive/refs/tags/v2.18.3.tar.gz"
  sha256 "cdf769825e6309f6af10a0b19175c8e723ead1118c43970c0bb0af3776c20044"
  license "GPL-3.0-only"
  head "https://github.com/WithSecureLabs/chainsaw.git", branch: "master"

  bottle do
    manifest_sha256 "df28fe9b790e810ca43356be0491d25c2c3e395d7e185164ade82c323c14027d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "94f10f3a5b1e0d76dc5c7798830f95dc9b8aa71202313198ee0db97683a2ec21"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d878fdfe10724f081d10963508021a3dd359154128d65dd178f889d339d5c6ee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b756c3ac2fbfb49a0a82aab4643d2659d9efc6b8e3fb9ac021cd2a6523fd852c"
    sha256 cellar: :any,                 arm64_linux:       "6f930cc7f059cad3a99e87223a49eea2cbac404da9a7dda15889c2a82a0370c4"
    sha256 cellar: :any,                 x86_64_linux:      "224ff7f692075bb58051e61a267cc645c66f7175e898c71d0885e1c00a31e8d8"
  end

  depends_on "rust" => :build

  uses_from_macos "llvm" => :build # for libclang

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    mkdir "chainsaw" do
      output = shell_output("#{bin}/chainsaw lint --kind chainsaw . 2>&1")
      assert_match "Validated 0 detection rules out of 0", output

      output = shell_output("#{bin}/chainsaw dump --json . 2>&1", 1)
      assert_match "Dumping the contents of forensic artefact", output
    end

    assert_match version.to_s, shell_output("#{bin}/chainsaw --version")
  end
end
