class Fastga < Formula
  desc "Pairwise whole genome aligner"
  homepage "https://github.com/thegenemyers/FASTGA"
  url "https://github.com/thegenemyers/FASTGA/archive/refs/tags/v1.5.2.tar.gz"
  sha256 "7e8374a79445165f63a3104040f7d87271c2742b4ebc0fbc35f9231dc306e2f6"
  license all_of: ["BSD-3-Clause", "MIT"]
  head "https://github.com/thegenemyers/FASTGA.git", branch: "main"

  bottle do
    manifest_sha256 "90cd345eb922508a3df93626ca2382ec101e6008685465b3ac0e4a8bfd232588"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "177877f3ed9df790192df3e5dae03417d061cb7a32786fc34fc3c096bc9ed640"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0ae5f59a5c720e29ac44b586975e91fa99b3d41777753c6cb21243958e7d7db4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fdfd0efab9ef32081bc91f33a78ced0385f4a2f497c36c3450260f8c37534959"
    sha256 cellar: :any,                 arm64_linux:       "18c3a2c46c52bc28d6738a642306fb41e2f269ace20a0413c9a05d82760ad20c"
    sha256 cellar: :any,                 x86_64_linux:      "9e7c9dfbce4ba7fb07aa47c65ba4ff7f3b80307533fa2ea426be73e59b4262ad"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    bin.mkpath
    system "make"
    system "make", "install", "DEST_DIR=#{bin}"
    pkgshare.install "EXAMPLE"
  end

  test do
    cp Dir["#{pkgshare}/EXAMPLE/HAP*.fasta.gz"], testpath
    system bin/"FastGA", "-vk", "-1:H1vH2", "HAP1", "HAP2"
    assert_path_exists "H1vH2.1aln"
  end
end
