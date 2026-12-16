# ML Kit discovers these classes from manifest metadata and calls their
# no-argument constructors via reflection. Keeping only the class names
# lets R8 remove the constructors in release builds.
-keep class com.google.mlkit.** implements com.google.firebase.components.ComponentRegistrar {
    public <init>();
}
