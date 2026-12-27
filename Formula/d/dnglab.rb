class Dnglab < Formula
  desc "Camera RAW to DNG file format converter"
  homepage "https://github.com/dnglab/dnglab"
  url "https://github.com/dnglab/dnglab/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "b538d1d31448f06560923fbd42e661aa13d9b607885f24c5819cf8198bc84c21"
  license "LGPL-2.1-only"

  bottle do
    manifest_sha256 "cc8525dddbdf7a9f2e7cba3a25af890516be21d3f0fe7392461c980ab6305ff7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c81f79a8523e243837512cd994a91d6cf48f9a7df9a504d65d7f53714f3c5dcf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1d9bb107166a0d657db79abfd7381b61883b999a681224313865eec7078f426f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "59db23247b07ccdbaf8731684d69a2e925fe3cd360bd3dfa8051be2c9ae835eb"
    sha256 cellar: :any,                 arm64_linux:       "2a868803f89807e961c273f500c7fbc0d4344101ef35c2864c239df91dcc1705"
    sha256 cellar: :any,                 x86_64_linux:      "8f0801b3cef656c5ab59372a937aadbf97def685f54204b7cfacb29404e14f01"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "bin/dnglab")

    generate_completions_from_executable(bin/"dnglab", "completions")

    system "cargo", "run", "--jobs", ENV.make_jobs.to_s, "--locked", "--release",
           "--package", "dnglab-mangen", "--", "manpages"
    man1.install Dir["manpages/*.1"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dnglab --version")

    touch testpath/"not_a_dng.dng"
    output = shell_output("#{bin}/dnglab analyze --raw-checksum not_a_dng.dng 2>&1", 7)
    assert_match "Error: No decoder found, model '', make: '', mode: ''", output
  end
end
