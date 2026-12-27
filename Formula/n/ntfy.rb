class Ntfy < Formula
  desc "Send push notifications to your phone or desktop via PUT/POST"
  homepage "https://ntfy.sh/"
  url "https://github.com/binwiederhier/ntfy/archive/refs/tags/v2.39.0.tar.gz"
  sha256 "6d811e503c773ad39033c3086b2a0a172aafcc0c2f028e77fff30d5cd1e8d524"
  license any_of: ["Apache-2.0", "GPL-2.0-only"]
  head "https://github.com/binwiederhier/ntfy.git", branch: "main"

  bottle do
    manifest_sha256 "f5023ff3b836dfea68be607bce8245c9a81dc337c055926373c13a11a07b7a32"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e8b516f0f568ade33e5e77f6ea517cf1a492e5b43c6949a1f78868983f016385"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e8b516f0f568ade33e5e77f6ea517cf1a492e5b43c6949a1f78868983f016385"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e8b516f0f568ade33e5e77f6ea517cf1a492e5b43c6949a1f78868983f016385"
    sha256 cellar: :any,                 arm64_linux:       "804b5ce469f984931117cc21b733c00f7d3191bca804283bf093d87df2e2e336"
    sha256 cellar: :any,                 x86_64_linux:      "bf8d787f1218f3c1ead1c004953ee8c72136ac41e614c8c1929cabdb92ac9f26"
  end

  depends_on "go" => :build

  # `test do` block publishes a message to ntfy.sh
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    tags = %w[noserver]
    if OS.linux?
      tags = %w[sqlite_omit_load_extension osusergo netgo]
      ENV["CGO_ENABLED"] = "1"
      # Workaround to avoid patchelf corruption when cgo is required
      if Hardware::CPU.arm64?
        ENV["GO_EXTLINK_ENABLED"] = "1"
        ENV.append "GOFLAGS", "-buildmode=pie"
      end
    end

    system "make", "cli-deps-static-sites"
    ldflags = "-X main.version=#{version} -X main.date=#{time.iso8601} -X main.commit=#{tap.user}"
    system "go", "build", *std_go_args(ldflags:, tags:)
  end

  test do
    require "securerandom"
    random_topic = SecureRandom.hex(6)

    ntfy_in = shell_output("#{bin}/ntfy publish #{random_topic} 'Test message from HomeBrew during build'")
    ohai ntfy_in
    sleep 5
    ntfy_out = shell_output("#{bin}/ntfy subscribe --poll #{random_topic}")
    ohai ntfy_out
    assert_match ntfy_in, ntfy_out
  end
end
