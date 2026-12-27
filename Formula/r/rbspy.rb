class Rbspy < Formula
  desc "Sampling profiler for Ruby"
  homepage "https://rbspy.github.io/"
  url "https://github.com/rbspy/rbspy/archive/refs/tags/v0.57.0.tar.gz"
  sha256 "7380587b62e0a6f39b91dac6377df5536f0e900af9b40c461f3ac62783214f45"
  license "MIT"

  bottle do
    manifest_sha256 "31fd23a2b6ca030cecc5b40beb0386c925bb89c11954fb3239032055a5830ec7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2d1ef209059768dd8fc04211661239f42d9dc0ace02cacd5048cf474a9d2f33a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "885c005cce821a4ecee90a97322aa935b2217a2c5752f5178ac928bd456e8f5c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "748357d26164490c6d5fa7c4ee7da69cef9de62998af67e3ddc68121c11cd80c"
    sha256 cellar: :any,                 arm64_linux:       "38548c3b7beb85955695e4e29a166db18bbb67146bdb2b9316a297d29917dd9a"
    sha256 cellar: :any,                 x86_64_linux:      "dd8a2b0bad6473b590f86377508f2d1a2a00fdd8f60f2f838ad9629c5884598c"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    recording = <<~EOS
      H4sICDJNbmAAA3JlcG9ydAC9ks1OwzAQhO88RbUnkKzGqfPTRIi34FRV1to11MKxLdtphaq8O
      w5QVEEPnHrd2ZlPu5ogon+nq7sTRBy8UTxgUtCXlBIIs8YPKkTtLPRAl9WSAYGYMCSe9JAXs0
      /JyKO2UnHlndxnc1O2bcfWrCJg0bpfct2UrOsopdOUsSmgzDmbU16dAyEapfxiIxcvo5Upk7c
      ZGZTBpA+Ke0w5Au5H+2bd0T5kDUV0ZkxnzY7GEDDaKuugpxP5SUbEK1Hfd/vgXgMOyyD+RkLx
      HPMXChHUsfj8SnHNdWayC6YQ4ibM9oIppbwJsywvoI8Davt0Gy6btgS83uWzq1XTEkj7oHDH5
      0lVreuqrlmTC/yPitZXK1rSlrbNV0U/ACePNHUiAwAA
    EOS

    (testpath/"recording.gz").write recording.delete("\n").unpack1("m")
    system bin/"rbspy", "report", "-f", "summary", "-i", "recording.gz",
                        "-o", "result"

    expected_result = <<~EOS
      % self  % total  name
      100.00   100.00  sleep [c function] - (unknown):0
        0.00   100.00  ccc - sample_program.rb:11
        0.00   100.00  bbb - sample_program.rb:7
        0.00   100.00  aaa - sample_program.rb:3
        0.00   100.00  <main> - sample_program.rb:13
    EOS
    assert_equal File.read("result"), expected_result
  end
end
