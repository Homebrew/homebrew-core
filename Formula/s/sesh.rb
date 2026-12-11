class Sesh < Formula
  desc "Smart session manager for the terminal"
  homepage "https://github.com/joshmedeski/sesh"
  url "https://github.com/joshmedeski/sesh/archive/refs/tags/v2.36.0.tar.gz"
  sha256 "ac614cd0ea6c73b984c06524c2c75add0e60dd9700a76b7b50c20ab0a5eee32a"
  license "MIT"
  head "https://github.com/joshmedeski/sesh.git", branch: "main"

  bottle do
    manifest_sha256 "a1fe2fe6a85e889ddd128222aba4752c0a596f94b3812271b4254196e625ff8d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "766ef8062760e3918f09c2bba7921c5e53a4e838b536a1859d007893b04714fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6e10b37df4e5ee796d146012c6ae9f4fad3be5d00702ef615f748e87682ee475"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "68a8a5a7184aa6d31eb92e4772540fa8be411519a0b3f2061acefa60a5388907"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8a0228d465c5340159bcd751e80c22f849edb8359c4de6a513fa4af951cd5d9d"
    sha256 cellar: :any,                 x86_64_linux:      "ee79b988124838a965167912b82f512d70dea1903aa35eb3b4391f7604a57977"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
    generate_completions_from_executable(bin/"sesh", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/sesh root 2>&1", 1)
    assert_match "No root found for session", output

    assert_match version.to_s, shell_output("#{bin}/sesh --version")
  end
end
