class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a license no single SPDX id describes: the
  # official binary is the Apache-2.0 open-source core plus proprietary
  # CloudCostTree Roots features; see
  # https://github.com/rulssss/cloudcosttree/blob/main/LICENSE
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.38/cloudcosttree-darwin-arm64"
      sha256 "4fea3209f53fee4eede65517307a177d21aa17b1dc8b6a2a63921abbd40c1928"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.38/cloudcosttree-darwin-amd64"
      sha256 "303ea603736b71ceec32fb320a1142cdcf90f2933dbaca972974e0a82c44e1eb"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.38/cloudcosttree-linux-arm64"
      sha256 "106f50ea90af4fe2f28971d3f1b0c36be1d7a1c165268c29c7b57552c116b9e4"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.38/cloudcosttree-linux-amd64"
      sha256 "d9ed736535126c5d801801ebd2a3d8553751c3e7a47f1cd1d4efe5f9b6388054"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.38/prices.json"
    sha256 "acb1e39c609e932a29324c2a42b2e7f5d5db44174264f80477a472917013fb1c"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
