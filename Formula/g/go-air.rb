class GoAir < Formula
  desc "Live reload for Go apps"
  homepage "https://github.com/air-verse/air"
  url "https://github.com/air-verse/air/archive/refs/tags/v1.67.5.tar.gz"
  sha256 "c7d8fdd7e6c0e5f4ec0ca8dc25d7887656d4df64cef38b6b05b0ae958cfed9ba"
  license "GPL-3.0-or-later"
  head "https://github.com/air-verse/air.git", branch: "master"

  bottle do
    manifest_sha256 "705ee6c3adefa97cbc2c6a7a3c1e6d63307d7b21d663a688b7b44bebf5af0de5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "16ab5fdfbd061a4e8afa9cccf0c925b6c811fd0cd7cf75bbbad49b0dd3cc8387"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "16ab5fdfbd061a4e8afa9cccf0c925b6c811fd0cd7cf75bbbad49b0dd3cc8387"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "16ab5fdfbd061a4e8afa9cccf0c925b6c811fd0cd7cf75bbbad49b0dd3cc8387"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4b89a7208a80b646407ba9cc69c09137adfa2be92d79658e8b3126a4491e7970"
    sha256 cellar: :any,                 x86_64_linux:      "a23abf191c85b25608504f1715fa6127e543d79fe66969317577219bcc792f3e"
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
