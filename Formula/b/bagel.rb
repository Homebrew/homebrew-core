class Bagel < Formula
  desc "CLI to audit posture and evaluate compromise blast radius"
  homepage "https://boostsecurityio.github.io/bagel/"
  url "https://github.com/boostsecurityio/bagel/archive/refs/tags/v0.7.2.tar.gz"
  sha256 "4e1c2629c9a5fc503322c90e54bfd760049b95eac9766ed6d3e2c0deb726fd14"
  license "GPL-3.0-or-later"
  head "https://github.com/boostsecurityio/bagel.git", branch: "main"

  bottle do
    manifest_sha256 "a8cd38330073daa6b416254553155afc133009fdc85fd2242c826f1c5aa3c827"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "32c40e17301023403b42f5a8079d86b99de5108aa4fb8c7ac869038637958325"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "32c40e17301023403b42f5a8079d86b99de5108aa4fb8c7ac869038637958325"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "32c40e17301023403b42f5a8079d86b99de5108aa4fb8c7ac869038637958325"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d1f5a742be0ec56ccd0e6a2b2db40557bbc4098331139de00f28b756be394675"
    sha256 cellar: :any,                 x86_64_linux:      "1520025d0b79ccff78374f0e43fc39c0ade0367a695393d042dad75e011595f9"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.Version=#{version}
      -X main.Commit=#{tap.user}
      -X main.Date=#{time.iso8601}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/bagel"

    generate_completions_from_executable(bin/"bagel", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bagel version")

    (testpath/"bagel.yaml").write <<~YAML
      version: 1
      file_index:
        base_dirs: ["#{testpath}"]
    YAML

    (testpath/".aws").mkpath
    (testpath/".aws/credentials").write <<~INI
      [default]
      aws_access_key_id = AKIAIOSFODNN7EXAMPLE
      aws_secret_access_key = wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
    INI

    # Removed the explicit '0' to satisfy brew audit
    output = shell_output("#{bin}/bagel scan --config #{testpath}/bagel.yaml")
    assert_match "AWS", output
  end
end
