# Proposed kustomization.yaml / site-config changes — viya-ns → LTS 2026.09

## site-config/sas-pyconfig/change-configuration.yaml

_Rationale: Deployment Notes, "Revised SAS Configurator for Open Source Transformer" — merge required, not a drop-in replacement. Diffed against the real `sas-bases/examples/sas-pyconfig/change-configuration.yaml` from the LTS 2026.09 deployment assets._

```diff
--- a/site-config/sas-pyconfig/change-configuration.yaml
+++ b/site-config/sas-pyconfig/change-configuration.yaml
@@
   - op: replace
     path: /data/default_py.configure_opts
     value: "--enable-optimizations"
-    #  - op: replace
-    #    path: /data/default_py.pip_install_opts
-    #    value: "--upgrade"
+  - op: replace
+    path: /data/default_py.pip_install_opts
+    value: "--upgrade"
   - op: replace
     path: /data/default_r.configure_opts
     value: "--enable-memory-profiling --enable-R-shlib --with-lapack=-llapack64 --with-blas=-lblas64 --with-readline=no --with-x=no --enable-BLAS-shlib"
   - op: replace
     path: /data/default_py.cflags
     value: "-fPIC"
   - op: replace
     path: /data/default_r.cflags
     value: "-fPIC"
+  - op: replace
+    path: /data/default_r.local_packages
+    value: "false"
   - op: replace
     path: /data/default_py.pip_install_packages
     value: "Prophet sas_kernel matplotlib sasoptpy sas-esppy NeuralProphet scipy Flask XGBoost TensorFlow pybase64 scikit-learn statsmodels sympy mlxtend Skl2onnx nbeats-pytorch ESRNN onnxruntime opencv-python zipfile38 json2 pyenchant nltk spacy gensim pyarrow great-expectations pandas==2.3.3 numpy==1.26.4 transformers openpyxl tableauhyperapi fredapi markdown-pdf MiniSom protobuf pyomo sasctl"
+    # NEEDS YOUR DECISION: SAS's 2026.09 example bundle pins numpy==2.4.6 (1.x -> 2.x major bump) instead
+    # of numpy==1.26.4 used here. Recommend keeping 1.26.4 (as shown) unless the rest of this package list
+    # (older XGBoost/TensorFlow/opencv-python builds in particular) has been validated against numpy 2.
   - op: replace
     path: /data/default_py.pip_r_packages
     value: "rpy2"
```

No other changes needed in this file — `global.enabled`/`python_enabled`/`r_enabled` stay `"true"` (don't let the merge procedure's new example, which defaults these to `"false"` for fresh installs, overwrite that).

## kustomization.yaml

_No changes proposed._ Every `sas-bases/...` path still exists unchanged in the LTS 2026.09 `sas-bases` tree (verified directly against the deployment assets, including the backup `ReplacementTransformer` path).
