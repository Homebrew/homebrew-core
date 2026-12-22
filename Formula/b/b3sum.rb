class B3sum < Formula
  desc "Command-line implementation of the BLAKE3 cryptographic hash function"
  homepage "https://github.com/BLAKE3-team/BLAKE3"
  url "https://github.com/BLAKE3-team/BLAKE3/archive/refs/tags/1.8.9.tar.gz"
  sha256 "e5c4e4cc0cf38530aa34ed9db3579e0bcfb8a130029f724196a7e8ec9be69748"
  license any_of: [
    "CC0-1.0",
    "Apache-2.0",
    "Apache-2.0" => { with: "LLVM-exception" },
  ]

  bottle do
    manifest_sha256 "c6982cf804ea103707621a364e3fcd267b6af5b21ab2d5868b60eefcb22a636d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8965575e479ac407820579eb3fbf76accabef30d8e0eb91cb32d345b24a8ca93"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e376e9a1d2b6ccf6a74bcccacab5d3bac81a0bcae63f50fdb0d95cbfdf9e3a6f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5667c6e6cb5ca6fce3be422f6e007c75b4e4d0c2d35bae717adc5e1a97dc6573"
    sha256 cellar: :any,                 arm64_linux:       "14103ddfe5790c0049bfa3fbe3ba36ef1a9b92883b7cd546672bc3ea85e6d5de"
    sha256 cellar: :any,                 x86_64_linux:      "b6bc9b202fc2e167da7909e7706ce595c71244dd5c0b502798c9d3b999e71a8e"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    cd "b3sum" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    cd "b3sum" do
      system "cargo", "install", *std_cargo_args
      buildpath.install "README.md"
    end
  end

  test do
    output = pipe_output(bin/"b3sum", "content\n", 0)
    assert_equal "df0c40684c6bda3958244ee330300fdcbc5a37fb7ae06fe886b786bc474be87e  -", output.strip
  end
end
