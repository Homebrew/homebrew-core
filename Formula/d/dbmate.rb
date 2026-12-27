class Dbmate < Formula
  desc "Lightweight, framework-agnostic database migration tool"
  homepage "https://github.com/amacneil/dbmate"
  url "https://github.com/amacneil/dbmate/archive/refs/tags/v2.39.0.tar.gz"
  sha256 "cf92fb8d0896f664d486b38b39e69fdf00bd326ff559ee046d5e689496a2bd9c"
  license "MIT"
  head "https://github.com/amacneil/dbmate.git", branch: "main"

  bottle do
    manifest_sha256 "243a59b2e13c729240eebd8f27bd922bac04abfbce915793b7683c5f44c08b45"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e83801c4dc10b954e6ea5dd7d17f1f53f8023d9b013ec6ae0bfe583ffcb17f92"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "944baf2a67d45f9cbb35f9e74d4f7b80bccbba79d26508c90a498f78cffaaebc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f77c59dfbebe7dfab01feeff8f970a6f81c54717a94bd555c07a403ee2ba53d4"
    sha256 cellar: :any,                 arm64_linux:       "1ad11d80418e2acacb8296d6857f6f0beda402a3975b1fae2e38b4d71d97fb2a"
    sha256 cellar: :any,                 x86_64_linux:      "b63f26826b8bb7edc0d0baa221e4f5b3221f4384ccdaab513b73115c2b94c832"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1"
    tags = %w[
      sqlite_omit_load_extension sqlite_json sqlite_fts5
    ]
    system "go", "build", *std_go_args(tags:)
  end

  test do
    (testpath/".env").write("DATABASE_URL=sqlite3:test.sqlite3")
    system bin/"dbmate", "create"
    assert_path_exists testpath/"test.sqlite3", "failed to create test.sqlite3"
  end
end
