class Chainsaw < Formula
  desc "Rapidly Search and Hunt through Windows Forensic Artefacts"
  homepage "https://github.com/WithSecureLabs/chainsaw"
  url "https://github.com/WithSecureLabs/chainsaw/archive/refs/tags/v2.18.1.tar.gz"
  sha256 "68b9abf1037ab0460554cfc3fa1d2d79505204fa2fea2b2b0547e39d5a99603e"
  license "GPL-3.0-only"
  head "https://github.com/WithSecureLabs/chainsaw.git", branch: "master"

  bottle do
    manifest_sha256 "ce32fe412e95a351fb80e5e9395b47c5bd4fa4a36210352b0df921af9c491e82"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "49b1bcbab58288d6570c40c39bffc5c3766ff59e1d0d5942d1ecc2ff446be8dd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2f66321484360158cdae0d9ebe1e0d25d9fbb6b35ebb046453c840889dd4acdf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eb5edceabaef539efd82187c352c0baac47e7f402bec5931f5c8b68d5353256c"
    sha256 cellar: :any,                 arm64_linux:       "e3af2836366908b6897d38e5bf07ab55255963585d085533538bf78c6d7138ae"
    sha256 cellar: :any,                 x86_64_linux:      "7fedd6122c2eacd05451fec8180aea63a70647c490c6426e970eedf465d95f41"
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
