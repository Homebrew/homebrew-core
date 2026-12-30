class GoAir < Formula
  desc "Live reload for Go apps"
  homepage "https://github.com/air-verse/air"
  url "https://github.com/air-verse/air/archive/refs/tags/v1.69.0.tar.gz"
  sha256 "0066735431d6c39e6e9d328dcc8004f58e2bc8fb06d89bbcd0b6ccf8772827c9"
  license "GPL-3.0-or-later"
  head "https://github.com/air-verse/air.git", branch: "master"

  bottle do
    manifest_sha256 "76956487a7042e3ddc8d94189b3d091b61cb961f778e23651902e9856e962428"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3af3985e6e66d483af4a8c90e7016015eea1f94b26e8bef98694cc5629ee44bb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3af3985e6e66d483af4a8c90e7016015eea1f94b26e8bef98694cc5629ee44bb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3af3985e6e66d483af4a8c90e7016015eea1f94b26e8bef98694cc5629ee44bb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e0fe050c92aa57163348e8a6c69ddd7a74464848b501ba315e7013202ae3e232"
    sha256 cellar: :any,                 x86_64_linux:      "aca0db82e123bffb1a0ede60aded1beb088e2242ec9d8910a3ac63cff0449c19"
  end

  depends_on "go"

  conflicts_with "air", because: "both install binaries with the same name"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.BuildTimestamp=#{time.iso8601}
      -X main.airVersion=v#{version}
      -X main.goVersion=#{Formula["go"].version}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"air")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/air -v 2>&1")
    (testpath/"air-test").mkpath
    cd testpath/"air-test" do
      system "go", "mod", "init", "air-test"
      system bin/"air", "init"
    end
    assert_path_exists testpath/"air-test/.air.toml"
  end
end
