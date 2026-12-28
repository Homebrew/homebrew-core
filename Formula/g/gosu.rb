class Gosu < Formula
  desc "Pragmatic language for the JVM"
  homepage "https://gosu-lang.github.io/"
  url "https://github.com/gosu-lang/gosu-lang/archive/refs/tags/v1.18.18.tar.gz"
  sha256 "3c88e58b359d7d50a50c0f6ab044e0a696c551717c113334d65dee4c8350d22d"
  license "Apache-2.0"
  head "https://github.com/gosu-lang/gosu-lang.git", branch: "main"

  bottle do
    manifest_sha256 "8e23873ad07da1fe117d2338a187e1c27fd3949a683d5c4eeb181ce776d5630c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "508cc472336abef107f7ceff0f11522ca46ec04087b3cfd4de61a9f9a97247e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5b369fec616ec6939cad79dfcdbf64703c69b84227d519314ee7f26b92e478eb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4c28a91fe4e99471e1f723d2be2a5a92b78746cd3b20239707902d53a7f5d0a6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b0f2e84f2520769c20c970d7924c3658e215b922ba550c19fd68c0fc1f0bf718"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "38e80bd93ef79463c49ed7803a5b1793a379bd2422b24972d7198fd517408f73"
  end

  depends_on "maven" => :build
  depends_on "openjdk@17"

  skip_clean "libexec/ext"

  # Drop gosu-doc (javadoc internals don't compile on JDK 17+) and gosu-ant-tools
  # (depends on gosu-doc, not part of the distribution), and uncomment
  # JDK 13+ TreeVisitor stubs upstream left disabled.
  patch :DATA

  # Unable to get `mvn dependency:go-offline` to fetch dependencies needed by `mvn package`.
  allow_network_access! :build

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home("17")

    system "mvn", "package"
    libexec.install Dir["gosu/target/gosu-#{version}-full/gosu-#{version}/*"]
    (libexec/"ext").mkpath
    (bin/"gosu").write_env_script libexec/"bin/gosu", Language::Java.java_home_env("17")
  end

  test do
    (testpath/"test.gsp").write 'print ("burp")'
    assert_equal "burp", shell_output("#{bin}/gosu test.gsp").chomp
  end
end

__END__
--- a/pom.xml
+++ b/pom.xml
@@ -26,12 +26,10 @@
   <modules>
     <module>gosu</module>
-    <module>gosu-ant-tools</module>
     <module>gosu-core</module>
     <module>gosu-core-api</module>
     <module>gosu-core-api-precompiled</module>
     <module>gosu-process</module>
     <module>gosu-lab</module>
-    <module>gosu-doc</module>
     <module>gosu-maven-compiler</module>
     <module>gosu-parent</module>
     <module>gosu-test</module>
--- a/gosu/pom.xml
+++ b/gosu/pom.xml
@@ -35,12 +35,6 @@
       <version>${project.version}</version>
       <scope>runtime</scope>
     </dependency>
-    <dependency>
-      <groupId>org.gosu-lang.gosu</groupId>
-      <artifactId>gosu-doc</artifactId>
-      <version>${project.version}</version>
-      <scope>runtime</scope>
-    </dependency>
   </dependencies>

   <build>
--- a/gosu-lab/src/main/java/editor/util/transform/java/visitor/GosuVisitor.java
+++ b/gosu-lab/src/main/java/editor/util/transform/java/visitor/GosuVisitor.java
@@ -2210,35 +2210,35 @@

   // Overrides for visitors new in Java 17...

-//  public String visitBindingPattern( BindingPatternTree node, Object o )
-//  {
-//    return null;
-//  }
+  public String visitBindingPattern( BindingPatternTree node, Object o )
+  {
+    return null;
+  }
 //
-//  public String visitDefaultCaseLabel( DefaultCaseLabelTree node, Object o )
-//  {
-//    return null;
-//  }
+  public String visitDefaultCaseLabel( DefaultCaseLabelTree node, Object o )
+  {
+    return null;
+  }
 //
-//  public String visitGuardedPattern( GuardedPatternTree node, Object o )
-//  {
-//    return null;
-//  }
-//
-//  public String visitParenthesizedPattern( ParenthesizedPatternTree node, Object o )
-//  {
-//    return null;
-//  }
+  public String visitGuardedPattern( GuardedPatternTree node, Object o )
+  {
+    return null;
+  }
 //
-//  public String visitSwitchExpression( SwitchExpressionTree node, Object o )
-//  {
-//    return null;
-//  }
+  public String visitParenthesizedPattern( ParenthesizedPatternTree node, Object o )
+  {
+    return null;
+  }
 //
-//  public String visitYield( YieldTree node, Object o )
-//  {
-//    return null;
-//  }
+  public String visitSwitchExpression( SwitchExpressionTree node, Object o )
+  {
+    return null;
+  }
+//
+  public String visitYield( YieldTree node, Object o )
+  {
+    return null;
+  }

   private void pushIndent()
   {
