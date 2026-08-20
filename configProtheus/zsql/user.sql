-- tabela de usuários

SELECT 
    USR_ID CODUSUARIO,
    RTRIM(USR_CODIGO) CODLOGIN,
    RTRIM(USR_NOME) NOME,
    COALESCE(TRIM(USR_EMAIL), ' ') EMAIL,
    COALESCE(TRIM(USR_DEPTO), ' ') DEPTO,
    COALESCE(TRIM(USR_CARGO), ' ') CARGO,
    CASE
        WHEN USR_MSBLQL = '1' THEN
            'SIM'
        ELSE
            'NAO'
    END BLOQUEADO
  FROM PQCVUE.SYS_USR;


select u.usr_id codusuario,
       u.usr_codigo codlogin,
       u.usr_nome nome,
       u.usr_email email,
       u.usr_depto depto,
       u.usr_cargo cargo,
       case
          when usr_msblql = '1' then
             'SIM'
          else
             'NAO'
       end bloqueado,
       m.usr_modulo codmodulo,
       m.usr_codmod modulo,
       mm.m_name nomemenu,
       f_function,
       n_desc,
       m.usr_nivel nivel,
       m.usr_acesso acesso
  from pqcvue.sys_usr u
 inner join pqcvue.sys_usr_module m
on u.usr_id = m.usr_id
 inner join (
   select m_id,
          m_name,
          f_function,
          n_desc
     from pqcvue.mpmenu_menu a
    inner join pqcvue.mpmenu_item i
   on a.m_id = i.i_id_menu
    inner join pqcvue.mpmenu_function f
   on i.i_id_func = f.f_id
    inner join pqcvue.mpmenu_i18n n
   on i_id = n_paren_id
    where 1 = 1
      and n_lang = '1'
      and substr(
      m_name,
      1,
      5
   ) <> '#BKP_'
) mm
on m.usr_arqmenu = mm.m_id
 where 1 = 1
   and m.usr_codmod = 'SIGAFIN'
   and u.usr_id = '001310';


select u.usr_id as "ID_USUARIO",
       u.usr_login as "LOGIN_USUARIO",
       u.usr_nome as "NOME_COMPLETO",  -- Em algumas versões (releases), pode estar como USR_NAME
       u.usr_status as "STATUS_USUARIO",
       m.umod_module as "MODULO_OU_MENU",
       a.uacc_rule as "TIPO_REGRA_ACESSO",
       g.ugrp_group as "GRUPO_PERTENCENTE"
  from pqcvue.sys_usr u
  left join pqcvue.sys_usr_module m
on u.usr_id = m.usr_id
  left join pqcvue.sys_usr_access a
on u.usr_id = a.usr_id
  left join pqcvue.sys_usr_groups g
on u.usr_id = g.usr_id
 where 
    -- U.USR_STATUS = '1' -- Descomente e ajuste se quiser trazer apenas usuários ativos
  1 = 1
 order by u.usr_login,
          m.umod_module;





select m_id,
       m_name,
       f_function,
       n_desc
  from pqcvue.mpmenu_menu a
 inner join pqcvue.mpmenu_item i
on a.m_id = i.i_id_menu
 inner join pqcvue.mpmenu_function f
on i.i_id_func = f.f_id
 inner join pqcvue.mpmenu_i18n n
on i_id_menu = n_paren_id
 where 1 = 1
   and n_lang = '1'
 
--    and usr_codigo = 'TOTALIT.CALVES'
   ;

select usr_id,
       usr_acesso,
       usr_modulo,
       usr_codmod,
       usr_nivel,
       m_name,
       m.*
  from pqcvue.sys_usr_module u
 inner join pqcvue.mpmenu_menu m
on u.usr_arqmenu = m.m_id
 where 1 = 1
   and upper(u.usr_arqmenu) not like '%\SYSTEM\%'
   and usr_id = '001410';



select column_name,
       data_type,
       data_length,
       a.*
  from all_tab_columns a
 where table_name like '%MPMENU%'
 order by column_id;


select *
  from pqcvue.mpmenu_function;
select *
  from pqcvue.mpmenu_menu;
select *
  from pqcvue.mpmenu_item;
select *
  from pqcvue.mpmenu_i18n;
select *
  from pqcvue.sys_usr_module;

select a.m_id,
       i.i_id_menu,
       i.i_id_func,
       f.f_id,
       i_id_menu,
       n_paren_id,
       m_id,
       m_name,
       f_function,
       n_desc,
       a.*
  from pqcvue.mpmenu_menu a
 inner join pqcvue.mpmenu_item i
on a.m_id = i.i_id_menu
 inner join pqcvue.mpmenu_function f
on i.i_id_func = f.f_id
 inner join pqcvue.mpmenu_i18n n
on i_id = n_paren_id
 where 1 = 1
   and n_lang = '1'
   and substr(
   m_name,
   1,
   5
) <> '#BKP_';

select *
  from pqcvue.mpmenu_menu a
 inner join pqcvue.mpmenu_i18n n
on m_id = n_paren_id
 where 1 = 1
   and n_lang = '1'
   and substr(
   m_name,
   1,
   5
) <> '#BKP_';


select *
  from pqcvue.sys_usr
 where 1 = 1
   and d_e_l_e_t_ = ' '
  --  and usr_id <> '000001'
   and usr_codigo like 'ILMA%'
  --  and usr_id = '000068'
   ;






  -- query oficial por enquanto

select u.usr_id codusuario,
       u.usr_codigo codlogin,
       u.usr_nome nome,
       u.usr_email email,
       u.usr_depto depto,
       u.usr_cargo cargo,
       case
          when usr_msblql = '1' then
             'SIM'
          else
             'NAO'
       end bloqueado,
       m.usr_modulo codmodulo,
       m.usr_codmod modulo,
       mm.m_name nomemenu,
       f_function,
       n_desc,
       m.usr_nivel nivel,
       m.usr_acesso acesso
  from pqcvue.sys_usr u
 inner join pqcvue.sys_usr_module m
on u.usr_id = m.usr_id
 inner join (
   select m_id,
          m_name,
          f_function,
          n_desc
     from pqcvue.mpmenu_menu a
    inner join pqcvue.mpmenu_item i
   on a.m_id = i.i_id_menu
    inner join pqcvue.mpmenu_function f
   on i.i_id_func = f.f_id
    inner join pqcvue.mpmenu_i18n n
   on i_id = n_paren_id
    where 1 = 1
      and n_lang = '1'
      and substr(
      m_name,
      1,
      5
   ) <> '#BKP_'
) mm
on m.usr_arqmenu = mm.m_id
 where 1 = 1;