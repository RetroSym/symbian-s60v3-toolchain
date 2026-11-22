// hellopyd: the smallest useful native module for Python for S60 1.4.5.
//   import hellopyd
//   hellopyd.hello()      -> 'Hello from native Symbian code'
//   hellopyd.add(2, 3)    -> 5
//   hellopyd.ticks()      -> system tick count (User::TickCount)
#include <e32std.h>
#include "Python.h"
#include "symbian_python_ext_util.h"

static PyObject* py_hello(PyObject* /*self*/, PyObject* /*args*/)
{
    return Py_BuildValue("s", "Hello from native Symbian code");
}

static PyObject* py_add(PyObject* /*self*/, PyObject* args)
{
    int a, b;
    if (!PyArg_ParseTuple(args, "ii", &a, &b))
        return NULL;
    return Py_BuildValue("i", a + b);
}

static PyObject* py_ticks(PyObject* /*self*/, PyObject* /*args*/)
{
    return Py_BuildValue("i", (int)User::TickCount());
}

static const PyMethodDef hellopyd_methods[] = {
    {"hello", (PyCFunction)py_hello, METH_NOARGS, NULL},
    {"add",   (PyCFunction)py_add,   METH_VARARGS, NULL},
    {"ticks", (PyCFunction)py_ticks, METH_NOARGS, NULL},
    {NULL, NULL, 0, NULL}
};

// PyS60 3rd Ed loads a .pyd with imp.load_dynamic and calls ordinal 1.
extern "C" {
DL_EXPORT(void) inithellopyd(void)
{
    Py_InitModule("hellopyd", (PyMethodDef*)hellopyd_methods);
}
}
