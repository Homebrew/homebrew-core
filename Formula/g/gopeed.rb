class Gopeed < Formula
  desc "Multi protocol download manager"
  homepage "https://gopeed.com"
  url "https://github.com/GopeedLab/gopeed/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "21968dcfaf24441e1c26300bfb04b7f6e71d79e691f1a0d1549dcba27a1d3202"
  license "GPL-3.0-or-later"
  head "https://github.com/GopeedLab/gopeed.git", branch: "main"

  bottle do
    manifest_sha256 "1e53d81c3bbba2a9969fd30def7692e7ffc6172e37e192dd521a8aa8b515db7b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4b708ddc3611ccb889641c7bb4603f027bee2fd66e21e38c73f77494e356f764"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3db2bcb833a6671d1f0439e22aad40131fbadcfc52af26cc8ddd8955ef005807"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eca912b84b66ada9d890652f4387c281ecfe5a2266533f40d560829c83e5eb9a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "209d989bc8ba1f5631dea32c18930cb7f8c4d03e434b3321cbb3a05c5ae84837"
    sha256 cellar: :any,                 x86_64_linux:      "87d1d2bdcd48fa8e376f25f93252d1b8d1858b3aaf699819a37a30e8dc63611a"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/gopeed"
  end

  test do
    output = shell_output("#{bin}/gopeed https://example.com/")
    assert_match "saving path: #{testpath}", output
    assert_match "Example Domain", (testpath/"example.com").read
  end
end
