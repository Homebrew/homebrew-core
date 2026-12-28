class Getparty < Formula
  desc "Multi-part HTTP download manager"
  homepage "https://github.com/vbauerster/getparty"
  url "https://github.com/vbauerster/getparty/archive/refs/tags/v1.29.4.tar.gz"
  sha256 "0ffd40c0fd425a1cac3b8988da1bbd18eba8e4961d93a1c4814922ec341108f3"
  license "BSD-3-Clause"
  head "https://github.com/vbauerster/getparty.git", branch: "master"

  bottle do
    manifest_sha256 "2c174d0c0df28f073a0b3ad0eca4ade8fc242a62633d9fbeecef5f19ae6168e4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6b9d40febd930a7ccea5d03d2ffbe1f66b89d19081f2cd03bf6eebcdd18cbbae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6b9d40febd930a7ccea5d03d2ffbe1f66b89d19081f2cd03bf6eebcdd18cbbae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6b9d40febd930a7ccea5d03d2ffbe1f66b89d19081f2cd03bf6eebcdd18cbbae"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fa96db51d69b7b58f6a39a4cfade93f2c62ff4a2168e1e12c20439fbf29c1859"
    sha256 cellar: :any,                 x86_64_linux:      "d932b5b7e8cb838bb007b11b0a7aeff5f8942f93794a6178117877187ae45b66"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    # The commit variable only displays 7 characters, so we can't use #{tap.user} or "Homebrew".
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=brew
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/getparty"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/getparty --version")

    output = shell_output("#{bin}/getparty http://media.vimcasts.org/videos/10/ascii_art.ogv")
    assert_match "\"ascii_art.ogv\" saved", output
  end
end
