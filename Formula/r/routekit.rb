class Routekit < Formula
  desc "Route internal DNS suffixes and backend networks through a macOS network service"
  homepage "https://github.com/thanhnd1o2/routekit"
  url "https://github.com/thanhnd1o2/routekit/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "bf277e9a40eb1743021a54fb52f9aad19259084206ad39999a645b9301a8162f"
  license "MIT"

  depends_on "go" => :build

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w"), "./cmd/routekit"
  end

  test do
    assert_match "Usage:", shell_output("#{bin}/routekit unknown-command 2>&1", 2)
  end
end
