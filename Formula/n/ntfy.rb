class Ntfy < Formula
  desc "Send push notifications to your phone or desktop via PUT/POST"
  homepage "https://ntfy.sh/"
  url "https://github.com/binwiederhier/ntfy/archive/refs/tags/v2.38.4.tar.gz"
  sha256 "c88ac398d05fcd89b25f20a139935b57d4256ff3d284eb3e9661145b942dba96"
  license any_of: ["Apache-2.0", "GPL-2.0-only"]
  head "https://github.com/binwiederhier/ntfy.git", branch: "main"

  bottle do
    manifest_sha256 "282c40779979c85597529b6ee76220c7047773f0ba8468428907288b292783d7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7f1faa62a3b2959433c67fd0eb19b29b9c3292d942f7c8ad1436ae292a012a4d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7f1faa62a3b2959433c67fd0eb19b29b9c3292d942f7c8ad1436ae292a012a4d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7f1faa62a3b2959433c67fd0eb19b29b9c3292d942f7c8ad1436ae292a012a4d"
    sha256 cellar: :any,                 arm64_linux:       "5737d0db587a85b1ff4c7b16537635638f397c53bf2dc4fc734008b6c5513abe"
    sha256 cellar: :any,                 x86_64_linux:      "8b9f872dfe6599b848d8a7054163ab7cf6e80ef2496daaddd18c1e870b890c42"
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
