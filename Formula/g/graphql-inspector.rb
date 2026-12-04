class GraphqlInspector < Formula
  desc "Validate schema, get schema change notifications, validate operations, and more"
  homepage "https://the-guild.dev/graphql/inspector"
  url "https://registry.npmjs.org/@graphql-inspector/cli/-/cli-7.0.11.tgz"
  sha256 "61c8200f9c04fbf6f23f448ec84e7b57b8da14a82016ad03154e9f684cc4433a"
  license "MIT"

  bottle do
    manifest_sha256 "72ff5c184e0267d6189a6c0cac34aaa961b9c29f8ebf721de5d5d83206c6e21e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6c03845e78e813f1352ff23f06aeb61c8675051ffcd1e7968cc8eacbf1b2ba3c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5884e6c6c908d5d1eb3654fb9a3bb9c933e9767e4da142bfb8bc2de363c75fba"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6c03845e78e813f1352ff23f06aeb61c8675051ffcd1e7968cc8eacbf1b2ba3c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6c03845e78e813f1352ff23f06aeb61c8675051ffcd1e7968cc8eacbf1b2ba3c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6c03845e78e813f1352ff23f06aeb61c8675051ffcd1e7968cc8eacbf1b2ba3c"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"oldSchema.graphql").write <<~GRAPHQL
      type Query {
        hello: String
      }
    GRAPHQL

    (testpath/"newSchema.graphql").write <<~GRAPHQL
      type Query {
        hello: String
        world: String
      }
    GRAPHQL

    diff_output = shell_output("#{bin}/graphql-inspector diff oldSchema.graphql newSchema.graphql")
    assert_match "Object field Query.world was added", diff_output
    assert_match "No breaking changes detected", diff_output

    system bin/"graphql-inspector", "introspect", "oldSchema.graphql"
    assert_path_exists "graphql.schema.json"
  end
end
