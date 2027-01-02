class ImessageExporter < Formula
  desc "Command-line tool to export and inspect local iMessage database"
  homepage "https://github.com/ReagentX/imessage-exporter"
  url "https://github.com/ReagentX/imessage-exporter/archive/refs/tags/6.0.0.tar.gz"
  sha256 "ab2468722816b1e395c99adc09c5e020cc917f2fa69a660a64730dc8c38b0b0a"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "008205ce3a020d045d87fb6650e6956edc9c5b6a8abd34a8432aede66e85041a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f92560d21b4de1cde3afa3d4799fba0a0865624dc90cb110d6da58f4dd346040"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a22ae86ffa7d3ac9b4e32883848ad55e5ca2010896e8d96325916cd0330b1acb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f7fce955219efb5fb2f649eea82992eb204b19a63e2c0d4ff2ed561cfa32f814"
    sha256 cellar: :any,                 arm64_linux:       "42f56a3b7b8b47d63533eb0d30de52bf0215c2d68fd22765fe2500d5476ef797"
    sha256 cellar: :any,                 x86_64_linux:      "f2dc48d340fcb5d483c1064a589e7fdbe65baebeb65bfbb6e83ec472ab6bfecf"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # manifest set to 0.0.0 for some reason, matching upstream build behavior
    # https://github.com/ReagentX/imessage-exporter/blob/develop/build.sh
    inreplace "imessage-exporter/Cargo.toml", "version = \"0.0.0\"",
                                              "version = \"#{version}\""
    system "cargo", "install", *std_cargo_args(path: "imessage-exporter")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/imessage-exporter --version")
    output = shell_output("#{bin}/imessage-exporter --diagnostics 2>&1", 1)
    assert_match "Invalid configuration", output
  end
end
