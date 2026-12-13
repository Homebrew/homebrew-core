class GoAir < Formula
  desc "Live reload for Go apps"
  homepage "https://github.com/air-verse/air"
  url "https://github.com/air-verse/air/archive/refs/tags/v1.67.6.tar.gz"
  sha256 "db1be7e3ba972bd64d95f98a89ae48a2137b19a3b92f4b332e361d88f508791a"
  license "GPL-3.0-or-later"
  head "https://github.com/air-verse/air.git", branch: "master"

  bottle do
    manifest_sha256 "398f6a9952ea2abc50471ed29b04021c0b7ae5e11c92f23e34b9eda9e9d7d98c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d0c757672c1c4b52382e25003293bcb098eeb2a66bf5c48c437cd4bbc8820071"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d0c757672c1c4b52382e25003293bcb098eeb2a66bf5c48c437cd4bbc8820071"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d0c757672c1c4b52382e25003293bcb098eeb2a66bf5c48c437cd4bbc8820071"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "91887a4beb1f98ca9e2d9f54c7ac07ce3984fe9f10c06c27d911ddbd8d4fd0d0"
    sha256 cellar: :any,                 x86_64_linux:      "61d6efbfa142fc8edfc67f5260909489775c83e93f2aba5f90b197f449ce80d1"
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
