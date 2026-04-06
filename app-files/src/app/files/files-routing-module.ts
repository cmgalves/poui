import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { FileList } from './file-list/file-list';
import { FileForm } from './file-form/file-form';

const routes: Routes = [
  { path: '', component: FileList },
  { path: 'new', component: FileForm },
  { path: 'edit/:id', component: FileForm }
];

@NgModule({
  imports: [RouterModule.forChild(routes)],
  exports: [RouterModule]
})
export class FilesRoutingModule { }
