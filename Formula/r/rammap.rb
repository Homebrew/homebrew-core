class Rammap < Formula
  desc "Extensible and performant aligner and read mapper"
  homepage "https://github.com/jwanglab/rammap"
  license "MIT"
  head "https://github.com/jwanglab/rammap.git", branch: "main"

  stable do
    url "https://github.com/jwanglab/rammap/archive/refs/tags/v1.3.0.tar.gz"
    sha256 "9eae7f0eb07cbdb668cf2520e28dc49426070eceb5c3bf2e75e4efc89b078559"

    patch do
      url "https://github.com/jwanglab/rammap/commit/f6fecb920b429f77e7bab5c5d8a91116160f9247.patch?full_index=1"
      sha256 "139ef59944fcbca6901c176545f29dd816d077c24f6ac4f50254074ecfbc3e1f"
      type :backport
      resolves "https://github.com/jwanglab/rammap/pull/21"
    end
  end

  bottle do
    manifest_sha256 "6231e4b87e6128c43ebdf7d8a73e5c0f544453b72039a138a7d75963681a1b3a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "60bfce6230ee4b09a511cd4490bef964bf56af1ef3960d8eac6dc07d26fc9724"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "941c5cea66a87500b49bcb9ab39864dfa9ea9a5fce22082a212aaebdce5b4ab2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e1c433be4755339c637df59c0c6aa699af204fcba60f019a0864f27baf4bf94c"
    sha256 cellar: :any,                 arm64_linux:       "368ad4399f2d5b14b00653269c47fe5b77e1338c210a0f37bdeba8f436234e8e"
    sha256 cellar: :any,                 x86_64_linux:      "ef3ec6e1802affdbf0e6e874ed3f5551f83c6e4f3f07d3158a1ea9abffd8602a"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "rammap")
  end

  test do
    # Deterministic pseudo-random reference; a repetitive one would not seed.
    seed = 12_345
    reference = Array.new(1200) do
      seed = ((seed * 1_103_515_245) + 12_345) % (2**31)
      "ACGT"[(seed >> 16) % 4]
    end.join
    wrapped_reference = reference.scan(/.{1,60}/).join("\n")
    (testpath/"ref.fa").write ">chr1\n#{wrapped_reference}\n"

    # A read lifted verbatim out of the reference, so it must align exactly.
    read = reference[300, 200]
    quality = "I" * read.length
    (testpath/"reads.fq").write "@read1\n#{read}\n+\n#{quality}\n"

    paf = shell_output("#{bin}/rammap -x map-ont ref.fa reads.fq 2>/dev/null")
    fields = paf.lines.first.chomp.split("\t")
    assert_equal "read1", fields[0]
    assert_equal "+", fields[4]
    assert_equal "chr1", fields[5]
    assert_equal "1200", fields[6]
    assert_equal "60", fields[11]
    assert_operator fields[9].to_i, :>=, 190

    sam = shell_output("#{bin}/rammap -x map-ont -a ref.fa reads.fq 2>/dev/null")
    assert_match "@SQ\tSN:chr1\tLN:1200", sam
    assert_match "200M", sam
    assert_match "NM:i:0", sam
  end
end
