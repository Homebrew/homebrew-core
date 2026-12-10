class Neatvi < Formula
  desc "Clone of ex/vi for editing bidirectional utf-8 text"
  homepage "https://repo.or.cz/neatvi.git"
  url "https://repo.or.cz/neatvi.git",
      tag:      "21",
      revision: "c45f9d5898fb39cc6d6e7795f90b2e8a4e5840d8"
  license "ISC"
  head "https://repo.or.cz/neatvi.git", branch: "master"

  bottle do
    manifest_sha256 "ec3928157b52c7f2213554d75645d72f005d5549bb1bbbe39fa7b6c33449e1c2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6aaf7668d0eec16a01c2fda8b53d14eb84a3c7c4fc2e5e601c0fc89fc4ff50a9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "093a19fbc9af472d4847a0f85aadf91409801e3ea55140a4d37b4f1237fc6927"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e8a67c8ee1f6d387d9dc720b3a8cb09f2ad035661e14e3c3be9384cc60f8a501"
    sha256 cellar: :any,                 arm64_linux:       "fe683f257241e436f8dfbb5e1a89eb12fdd14b710fbc2026389a0a960d014b24"
    sha256 cellar: :any,                 x86_64_linux:      "437805c447a28d4ee662cd9d15918f1c338b13b5ac4496122e341d823228d86c"
  end

  deny_network_access!

  def install
    system "make"
    bin.install "vi" => "neatvi"
  end

  test do
    pipe_output(bin/"neatvi", ":q\n")
  end
end
