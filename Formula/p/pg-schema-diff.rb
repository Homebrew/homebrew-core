class PgSchemaDiff < Formula
  desc "Diff Postgres schemas and generating SQL migrations"
  homepage "https://github.com/stripe/pg-schema-diff"
  url "https://github.com/stripe/pg-schema-diff/archive/refs/tags/v1.0.10.tar.gz"
  sha256 "1ccc9f5993a5d8227c2644741ff9f108143dae4b76e3402913e95b7e8ed8a177"
  license "MIT"
  head "https://github.com/stripe/pg-schema-diff.git", branch: "main"

  bottle do
    manifest_sha256 "e7a9f3e4df58db04e713360033bdca073ab62bb4e6734342d01f95aa09d00902"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "17f11f2d36d475613b57a6e26f679a584fec0518aa80573d3a8649ed9ef37432"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "17f11f2d36d475613b57a6e26f679a584fec0518aa80573d3a8649ed9ef37432"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "17f11f2d36d475613b57a6e26f679a584fec0518aa80573d3a8649ed9ef37432"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d7fe0f9e7ecdfb88af35bf3c6d680f0ef5186a2dc42f2f3512e438ef2942ca03"
    sha256 cellar: :any,                 x86_64_linux:      "89278edc08e0e2192224334db4fa6b5d5d2d9f8e4c7dd72acc24113afeb6211c"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/pg-schema-diff"

    generate_completions_from_executable(bin/"pg-schema-diff", shell_parameter_format: :cobra)
  end

  test do
    pg_port = free_port
    dsn = "postgres://postgres:postgres@127.0.0.1:#{pg_port}/postgres?sslmode=disable"

    output = shell_output("#{bin}/pg-schema-diff plan --from-dsn '#{dsn}' --to-dir #{testpath} 2>&1", 1)
    assert_match "Error: creating temp db factory", output
  end
end
