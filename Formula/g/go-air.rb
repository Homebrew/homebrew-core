class GoAir < Formula
  desc "Live reload for Go apps"
  homepage "https://github.com/air-verse/air"
  url "https://github.com/air-verse/air/archive/refs/tags/v1.68.0.tar.gz"
  sha256 "aa1d7d3b83e88efa9150adb3f60a5c9b11fed6d5d7932dc4dc488f970642858d"
  license "GPL-3.0-or-later"
  head "https://github.com/air-verse/air.git", branch: "master"

  bottle do
    manifest_sha256 "70224560473f2750da74a33a74649e5f91b435b67f211059e23568e412ed5573"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1ab4f70c1a9266a78cb1350773b4cb78fcdea445ae19765fdbf32167b19072ca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1ab4f70c1a9266a78cb1350773b4cb78fcdea445ae19765fdbf32167b19072ca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1ab4f70c1a9266a78cb1350773b4cb78fcdea445ae19765fdbf32167b19072ca"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "308e2de043312e3ebc023e938ad4f9603c122ff42952f523408adac4dddedd35"
    sha256 cellar: :any,                 x86_64_linux:      "4383ad2e4242412c89f526f36f741976c68583d6aae6cd7744a518a535922333"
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
